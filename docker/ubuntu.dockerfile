# syntax=docker/dockerfile:1
#
# Builds these stages, starting from a stock Ubuntu image:
#
#   OS_IMAGE (ubuntu:24.04 or ubuntu:26.04)
#   │
#   ▼
#   base                                       OS packages and compiler toolchains
#   ├── throw-away-deploy ┄┄┄┄┄┄┄┄┄┄┄┄┄┐       compiles all robotFarm libraries and wheels
#   ▼                                  ┊ /opt/robotFarm
#   deploy ◄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┘       /opt/robotFarm ready to consume
#
#   ───►  FROM inheritance
#   ┄┄┄►  COPY --from
#
# docker-bake.hcl sets OS_IMAGE and names the resulting images.

ARG OS_IMAGE=ubuntu:26.04


# base: OS packages and compiler toolchains.
FROM ${OS_IMAGE} AS base

ARG OS_IMAGE
ARG TARGETARCH
# Each operating system and processor architecture keeps its own caches, e.g. robotFarm-ubuntu:26.04-amd64.
ENV CACHE_ID=robotFarm-${OS_IMAGE%%@*}-${TARGETARCH}
ENV DEBIAN_FRONTEND=noninteractive
ENV PATH=/usr/local/cuda/bin:${PATH}

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Docker's Ubuntu images delete every package apt downloads, which would empty the cache mounts below.
RUN rm -f /etc/apt/apt.conf.d/docker-clean

# Leave documentation and unused locales out of installed packages.
COPY <<'CONF' /etc/dpkg/dpkg.cfg.d/01_nodoc
path-exclude /usr/share/doc/*
path-exclude /usr/share/man/*
path-exclude /usr/share/info/*
path-exclude /usr/share/locale/*
path-include /usr/share/locale/locale.alias
path-include /usr/share/locale/en*/*
CONF

# Retry failed downloads, and avoid the proxy caching that causes hash mismatches.
COPY <<'CONF' /etc/apt/apt.conf.d/90reliable-downloads
Acquire::Retries "5";
Acquire::http::Timeout "30";
Acquire::https::Timeout "30";
Acquire::http::Pipeline-Depth 0;
Acquire::https::Pipeline-Depth 0;
Acquire::http::No-Cache true;
Acquire::https::No-Cache true;
Acquire::BrokenProxy true;
CONF

# Upgrade the OS and add the vendor apt sources robotFarm needs (Python 3.14 comes from deadsnakes on 24.04).
RUN --mount=type=cache,target=/var/cache/apt,id=${CACHE_ID}-apt-packages,sharing=locked                                           \
    --mount=type=cache,target=/var/lib/apt/lists,id=${CACHE_ID}-apt-lists,sharing=locked                                          \
    --mount=type=bind,source=external/infraCommons/tools/apt/addAptSources.sh,target=/tmp/robotFarm-src/external/infraCommons/tools/apt/addAptSources.sh,ro \
    apt-get update &&                                                                                                             \
    apt-get full-upgrade -y --no-install-recommends &&                                                                            \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg jq software-properties-common &&                        \
    bash /tmp/robotFarm-src/external/infraCommons/tools/apt/addAptSources.sh -y &&                                                \
    if [[ "$(. /etc/os-release && echo "${VERSION_ID}")" == 24.04 ]]; then                                                        \
      bash /tmp/robotFarm-src/external/infraCommons/tools/apt/addAptSources.sh -y deadsnakes;                                     \
    fi &&                                                                                                                         \
    apt-get autoremove -y --no-install-recommends

# Install the OS packages listed in systemDependencies.json.
RUN --mount=type=cache,target=/var/cache/apt,id=${CACHE_ID}-apt-packages,sharing=locked                                                       \
    --mount=type=cache,target=/var/lib/apt/lists,id=${CACHE_ID}-apt-lists,sharing=locked                                                      \
    --mount=type=bind,source=external/infraCommons/tools/extractDependencies.sh,target=/tmp/robotFarm-src/external/infraCommons/tools/extractDependencies.sh,ro \
    --mount=type=bind,source=systemDependencies.json,target=/tmp/robotFarm-src/systemDependencies.json,ro                                     \
    apt-get update &&                                                                                                                         \
    apt-get full-upgrade -y --no-install-recommends &&                                                                                        \
    apt-get install -y --no-install-recommends                                                                                                \
      $(sh /tmp/robotFarm-src/external/infraCommons/tools/extractDependencies.sh                                                              \
          "$(jq -r '.groups[].group' /tmp/robotFarm-src/systemDependencies.json)"                                                             \
          /tmp/robotFarm-src/systemDependencies.json)

# Ubuntu 24.04's libcurl 8.5 mishandles GitHub's HTTP/2 early hints as an authentication prompt.
RUN if [[ "$(. /etc/os-release && echo "${VERSION_ID}")" == 24.04 ]]; then                         \
      git config --system http.version HTTP/1.1;                                                   \
    fi

# Make the newest installed GCC the default compiler.
RUN gnu=$(ls /usr/bin | grep -E '^gcc-[0-9]+$' | sort -V | tail -n 1 | cut -d- -f2) &&            \
    update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-${gnu} 100                         \
      --slave /usr/bin/g++ g++ /usr/bin/g++-${gnu}                                                 \
      --slave /usr/bin/gfortran gfortran /usr/bin/gfortran-${gnu} &&                               \
    update-alternatives --install /usr/bin/cc cc /usr/bin/gcc 100 &&                               \
    update-alternatives --install /usr/bin/c++ c++ /usr/bin/g++ 100

# Make the newest installed Clang the default for the unversioned names.
RUN llvm=$(ls /usr/bin | grep -E '^clang-[0-9]+$' | sort -V | tail -n 1 | cut -d- -f2) &&         \
    update-alternatives --install /usr/bin/clang clang /usr/bin/clang-${llvm} 100                  \
      --slave /usr/bin/clang++ clang++ /usr/bin/clang++-${llvm}                                    \
      --slave /usr/bin/flang flang /usr/bin/flang-${llvm}

# Make the versioned Rust the default on Ubuntu 24.04, whose own 1.75 is too old for Zenoh.
RUN rust=$(ls /usr/bin | grep -E '^rustc-1\.[0-9]+$' | sort -V | tail -n 1 | cut -d- -f2 || true) && \
    if [[ -n "${rust}" ]]; then                                                                    \
      update-alternatives --install /usr/bin/rustc rustc /usr/bin/rustc-${rust} 100 &&             \
      update-alternatives --install /usr/bin/cargo cargo /usr/bin/cargo-${rust} 100;               \
    fi

# apt.llvm.org's libomp-N-dev packages conflict, so clang-21 borrows libomp-22's omp.h.
RUN ln -s /usr/lib/llvm-22/lib/clang/22/include/omp.h                                              \
          /usr/lib/llvm-21/lib/clang/21/include/omp.h

# Add uv, which builds and installs the Python wheels here and in consumers' images.
COPY --from=ghcr.io/astral-sh/uv:0.14.0 /uv /usr/local/bin/uv


# throw-away-deploy: compiles robotFarm into /opt/robotFarm so source and build trees never reach deploy.
FROM base AS throw-away-deploy

ARG COMPILER_LAUNCHER=
ARG CUDA_ARCHITECTURES=
ENV QEMU_CPU=neoverse-n1
# Ubuntu images set no locale, and CMake needs a UTF-8 one to unpack PyTorch's non-ASCII file names.
ENV LANG=C.UTF-8
# ccache and uv each keep a directory under XDG_CACHE_HOME; cargo needs its own variable.
ENV XDG_CACHE_HOME=/var/cache/robotFarm
ENV CARGO_HOME=/var/cache/robotFarm/cargo
# The cache mount is a separate file system, which uv cannot hard-link from.
ENV UV_LINK_MODE=copy

# Add Ninja 1.14, which is not released yet. It shares one pool of jobs with every build it starts.
ADD https://github.com/ninja-build/ninja.git#c81aa3f9d4656974ddff6fa108705dc266b7cebf /tmp/ninja-src
RUN cmake -S /tmp/ninja-src -B /tmp/ninja-build -G Ninja                                           \
      -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=Release &&                                            \
    cmake --build /tmp/ninja-build --target install &&                                             \
    rm -rf /tmp/ninja-src /tmp/ninja-build

# Compile every library and wheel, then drop the build tree.
# Parallel jobs = min(cores, round(RAM / 4 GiB)), computed at run time to keep host RAM/cores out of the cache key.
# Ninja shares them among all libraries. Only ArduPilot's waf cannot join, and reads JOBS.
# ONNX Runtime's largest kernels need more memory, so at most round(RAM / 6 GiB) of them compile at once.
RUN --mount=type=bind,source=CMakeLists.txt,target=/tmp/robotFarm-src/CMakeLists.txt,ro                                             \
    --mount=type=bind,source=CMakePresets.json,target=/tmp/robotFarm-src/CMakePresets.json,ro                                       \
    --mount=type=bind,source=pyproject.toml,target=/tmp/robotFarm-src/pyproject.toml,ro                                             \
    --mount=type=bind,source=systemDependencies.json,target=/tmp/robotFarm-src/systemDependencies.json,ro                           \
    --mount=type=bind,source=cmake,target=/tmp/robotFarm-src/cmake,ro                                                               \
    --mount=type=bind,source=externalProjects,target=/tmp/robotFarm-src/externalProjects,ro                                         \
    --mount=type=bind,source=patches,target=/tmp/robotFarm-src/patches,ro                                                           \
    --mount=type=bind,source=external/infraCommons/cmake,target=/tmp/robotFarm-src/external/infraCommons/cmake,ro                   \
    --mount=type=bind,source=external/infraCommons/tools/extractDependencies.sh,target=/tmp/robotFarm-src/external/infraCommons/tools/extractDependencies.sh,ro \
    --mount=type=cache,target=/var/cache/robotFarm,id=${CACHE_ID}                                                                   \
    memoryJobs=$(awk '/MemTotal/ {printf "%.0f", $2 / (4 * 1024 * 1024)}' /proc/meminfo) &&                                         \
    cores=$(nproc) &&                                                                                                               \
    jobs=$(( memoryJobs < cores ? memoryJobs : cores )) &&                                                                          \
    jobs=$(( jobs > 0 ? jobs : 1 )) &&                                                                                              \
    kernelJobs=$(awk '/MemTotal/ {jobs = int($2 / (6 * 1024 * 1024) + 0.5); print (jobs > 0 ? jobs : 1)}' /proc/meminfo) &&         \
    ccache --set-config=max_size=100G &&                                                                                            \
    ccache --zero-stats &&                                                                                                          \
    cmake -S /tmp/robotFarm-src                                                                                                     \
          -B /tmp/robotFarm-build                                                                                                   \
          --preset gnu-shared                                                                                                       \
          -DROBOT_FARM_DOWNLOAD_DIR=/var/cache/robotFarm/downloads                                                                  \
          -DROBOT_FARM_ONNXRUNTIME_KERNEL_JOBS=${kernelJobs}                                                                        \
          ${COMPILER_LAUNCHER:+-DCMAKE_C_COMPILER_LAUNCHER=${COMPILER_LAUNCHER}}                                                    \
          ${COMPILER_LAUNCHER:+-DCMAKE_CXX_COMPILER_LAUNCHER=${COMPILER_LAUNCHER}}                                                  \
          ${COMPILER_LAUNCHER:+-DCMAKE_CUDA_COMPILER_LAUNCHER=${COMPILER_LAUNCHER}}                                                 \
          ${CUDA_ARCHITECTURES:+-DCMAKE_CUDA_ARCHITECTURES=${CUDA_ARCHITECTURES}} &&                                                \
    JOBS="${jobs}" cmake --build /tmp/robotFarm-build --parallel "${jobs}" -- --jobserver-pool &&                                   \
    ccache --show-stats &&                                                                                                          \
    uv cache prune &&                                                                                                               \
    rm -rf /tmp/robotFarm-build


# deploy: /opt/robotFarm installed onto base, ready for downstream consumers.
FROM base AS deploy

# Let CMake find robotFarm's packages without further options.
ENV CMAKE_PREFIX_PATH=/opt/robotFarm

# Copy in the finished libraries and wheels.
COPY --from=throw-away-deploy /opt/robotFarm /opt/robotFarm
