# syntax=docker/dockerfile:1.7

ARG BASE_IMAGE=ubuntu:26.04
ARG BASE_DIGEST=

FROM ${BASE_IMAGE}${BASE_DIGEST:+@}${BASE_DIGEST} AS base

ARG BASE_IMAGE
ARG TARGETARCH
ENV CACHE_NAMESPACE=robotfarm-${BASE_IMAGE}-${TARGETARCH}
ENV DEBIAN_FRONTEND=noninteractive

# nvcc installs outside the default PATH.
ENV PATH=/usr/local/cuda/bin:${PATH}

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Drop docs and non-English locales; harden apt against flaky proxies and mirrors.
RUN printf '%s\n'                                                                                  \
      'path-exclude /usr/share/doc/*'                                                              \
      'path-exclude /usr/share/man/*'                                                              \
      'path-include /usr/share/locale/locale.alias'                                                \
      'path-include /usr/share/locale/en*/*'                                                       \
      'path-exclude /usr/share/locale/*'                                                           \
      'path-exclude /usr/share/info/*'                                                             \
      > /etc/dpkg/dpkg.cfg.d/01_nodoc &&                                                           \
    printf '%s\n'                                                                                  \
      'Acquire::http::Pipeline-Depth 0;'                                                           \
      'Acquire::https::Pipeline-Depth 0;'                                                          \
      'Acquire::http::No-Cache true;'                                                              \
      'Acquire::https::No-Cache true;'                                                             \
      'Acquire::BrokenProxy true;'                                                                 \
      'Acquire::Retries "5";'                                                                      \
      'Acquire::http::Timeout "30";'                                                               \
      'Acquire::https::Timeout "30";'                                                              \
      > /etc/apt/apt.conf.d/90robotfarm

# Python 3.14 comes from deadsnakes on ubuntu 24.04.
RUN --mount=type=cache,target=/var/cache/apt,id=${CACHE_NAMESPACE}-apt-cache,sharing=locked                             \
    --mount=type=cache,target=/var/lib/apt/lists,id=${CACHE_NAMESPACE}-apt-lists,sharing=locked                         \
    --mount=type=bind,src=external/infraCommons/tools/apt/addAptSources.sh,dst=/tmp/tools/addAptSources.sh,ro           \
    apt-get update &&                                                                                                   \
    apt-get full-upgrade -y --no-install-recommends &&                                                                  \
    apt-get install -y --no-install-recommends                                                                          \
      ca-certificates curl gettext-base gnupg jq software-properties-common &&                                          \
    bash /tmp/tools/addAptSources.sh -y &&                                                                              \
    if [[ "$(. /etc/os-release && echo "${VERSION_ID}")" == 24.04 ]]; then                                              \
      bash /tmp/tools/addAptSources.sh -y deadsnakes;                                                                   \
    fi

RUN --mount=type=cache,target=/var/cache/apt,id=${CACHE_NAMESPACE}-apt-cache,sharing=locked                             \
    --mount=type=cache,target=/var/lib/apt/lists,id=${CACHE_NAMESPACE}-apt-lists,sharing=locked                         \
    --mount=type=bind,src=external/infraCommons/tools/extractDependencies.sh,dst=/tmp/tools/extractDependencies.sh,ro   \
    --mount=type=bind,src=systemDependencies.json,dst=/tmp/systemDependencies.json,ro                                   \
    apt-get update &&                                                                                                   \
    apt-get full-upgrade -y --no-install-recommends &&                                                                  \
    apt-get install -y --no-install-recommends                                                                          \
      $(sh /tmp/tools/extractDependencies.sh "$(jq -r '.groups[].group' /tmp/systemDependencies.json)"                  \
                                             /tmp/systemDependencies.json)

# ubuntu 24.04's libcurl 8.5 mishandles GitHub's HTTP/2 early hints as an auth prompt.
RUN if [[ "$(. /etc/os-release && echo "${VERSION_ID}")" == 24.04 ]]; then                         \
      git config --system http.version HTTP/1.1;                                                   \
    fi

RUN gnu=$(ls /usr/bin | grep -E '^gcc-[0-9]+$' | sort -V | tail -n 1 | cut -d- -f2) &&            \
    update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-${gnu} 100                         \
      --slave /usr/bin/g++ g++ /usr/bin/g++-${gnu}                                                 \
      --slave /usr/bin/gfortran gfortran /usr/bin/gfortran-${gnu} &&                               \
    update-alternatives --install /usr/bin/cc cc /usr/bin/gcc 100 &&                               \
    update-alternatives --install /usr/bin/c++ c++ /usr/bin/g++ 100

RUN llvm=$(ls /usr/bin | grep -E '^clang-[0-9]+$' | sort -V | tail -n 1 | cut -d- -f2) &&         \
    update-alternatives --install /usr/bin/clang clang /usr/bin/clang-${llvm} 100                  \
      --slave /usr/bin/clang++ clang++ /usr/bin/clang++-${llvm}                                    \
      --slave /usr/bin/flang flang /usr/bin/flang-${llvm}

# zenoh needs a newer rust than ubuntu 24.04's 1.75, so that release installs a versioned one.
RUN rust=$(ls /usr/bin | grep -E '^rustc-1\.[0-9]+$' | sort -V | tail -n 1 | cut -d- -f2 || true) && \
    if [ -n "${rust}" ]; then                                                                      \
      update-alternatives --install /usr/bin/rustc rustc /usr/bin/rustc-${rust} 100 &&             \
      update-alternatives --install /usr/bin/cargo cargo /usr/bin/cargo-${rust} 100;               \
    fi

# apt.llvm.org's libomp-N-dev packages conflict, so clang-21 borrows libomp-22's omp.h.
RUN ln -s /usr/lib/llvm-22/lib/clang/22/include/omp.h                                              \
          /usr/lib/llvm-21/lib/clang/21/include/omp.h


FROM base AS build

ARG COMPILER_LAUNCHER=
ARG CUDA_ARCHITECTURES=

# OpenBLAS's CPU probe hits SIGILL on QEMU's default arm64 model; native hosts ignore this.
ENV QEMU_CPU=cortex-a72
ENV CCACHE_DIR=/var/cache/ccache
ENV CARGO_HOME=/var/cache/cargo

# Jobs = min(cores, RAM / 4 GiB), computed at run time to keep the host out of the cache key.
RUN --mount=type=bind,target=/tmp/robotFarm-src                                                    \
    --mount=type=cache,target=/var/cache/ccache,id=${CACHE_NAMESPACE}-ccache                       \
    --mount=type=cache,target=/var/cache/cargo,id=${CACHE_NAMESPACE}-cargo                         \
    memoryJobs=$(( $(awk '/MemTotal/ {print $2}' /proc/meminfo) / (4 * 1024 * 1024) )) &&          \
    jobs=$(( memoryJobs < $(nproc) ? memoryJobs : $(nproc) )) &&                                   \
    jobs=$(( jobs > 0 ? jobs : 1 )) &&                                                             \
    export CMAKE_BUILD_PARALLEL_LEVEL=${jobs} CARGO_BUILD_JOBS=${jobs} &&                          \
    export JOBS=${jobs} MAX_JOBS=${jobs} &&                                                        \
    ccache --set-config=max_size=150G &&                                                           \
    ccache --zero-stats &&                                                                         \
    cmake -S /tmp/robotFarm-src                                                                    \
          -B /tmp/robotFarm-build                                                                  \
          --preset gnu-shared                                                                      \
          ${COMPILER_LAUNCHER:+-DCMAKE_C_COMPILER_LAUNCHER=${COMPILER_LAUNCHER}}                   \
          ${COMPILER_LAUNCHER:+-DCMAKE_CXX_COMPILER_LAUNCHER=${COMPILER_LAUNCHER}}                 \
          ${COMPILER_LAUNCHER:+-DCMAKE_CUDA_COMPILER_LAUNCHER=${COMPILER_LAUNCHER}}                \
          ${CUDA_ARCHITECTURES:+-DCMAKE_CUDA_ARCHITECTURES=${CUDA_ARCHITECTURES}} &&               \
    cmake --build /tmp/robotFarm-build --parallel 1 &&                                             \
    cmake --install /tmp/robotFarm-build &&                                                        \
    ccache --show-stats &&                                                                         \
    rm -rf /tmp/robotFarm-build


FROM base AS deploy

COPY --from=build /opt/robotFarm /opt/robotFarm
ENV CMAKE_PREFIX_PATH=/opt/robotFarm
