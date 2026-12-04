# syntax=docker/dockerfile:1.7
ARG OS_BASE=ghcr.io/ajakhotia/infracommons/weekly-base/ubuntu-24-04:latest

FROM ${OS_BASE} AS base

ARG OS_BASE
ENV OS_BASE=${OS_BASE}
ENV APT_VAR_CACHE_ID=robotfarm-apt-var-cache-${OS_BASE}
ENV APT_LIST_CACHE_ID=robotfarm-apt-list-cache-${OS_BASE}
ENV DEBIAN_FRONTEND=noninteractive

# The CUDA toolkit installs outside the default search paths. Put it on PATH so that builds
# resolve nvcc by default, mirroring how update-alternatives resolves the host compilers
# further down.
ENV PATH=/usr/local/cuda/bin:${PATH}

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# The base image already ships the vendor apt sources and the bootstrap package set. jq and
# gettext-base are the two extra tools extractDependencies.sh needs: jq parses
# systemDependencies.json, and envsubst from gettext-base expands --expand variables.
RUN --mount=type=cache,target=/var/cache/apt,id=${APT_VAR_CACHE_ID},sharing=locked                  \
    --mount=type=cache,target=/var/lib/apt/lists,id=${APT_LIST_CACHE_ID},sharing=locked             \
    apt-get update &&                                                                               \
    apt-get install -y --no-install-recommends                                                      \
      gettext-base jq

# Python bindings and wheels build for Python 3.14, which ubuntu 22.04 and 24.04 take from the
# deadsnakes PPA.
RUN --mount=type=bind,src=external/infraCommons/tools/apt/addAptSources.sh,dst=/tmp/tools/addAptSources.sh,ro           \
    if [[ "${OS_BASE}" == *ubuntu-22-04* || "${OS_BASE}" == *ubuntu-24-04* ]]; then                                     \
      bash /tmp/tools/addAptSources.sh -y deadsnakes;                                                                   \
    fi

RUN --mount=type=cache,target=/var/cache/apt,id=${APT_VAR_CACHE_ID},sharing=locked                                      \
    --mount=type=cache,target=/var/lib/apt/lists,id=${APT_LIST_CACHE_ID},sharing=locked                                 \
    --mount=type=bind,src=external/infraCommons/tools/extractDependencies.sh,dst=/tmp/tools/extractDependencies.sh,ro   \
    --mount=type=bind,src=systemDependencies.json,dst=/tmp/systemDependencies.json,ro                                   \
    apt-get update &&                                                                                                   \
    apt-get install -y --no-install-recommends                                                                          \
      $(sh /tmp/tools/extractDependencies.sh Basics /tmp/systemDependencies.json)

# Install the compiler toolchains together with the per-external-project
# system dependencies for every project compiled inside this image. Groups
# without an entry in systemDependencies.json are silently skipped by the
# script, so listing every externalProjects/*.cmake entry is safe. A group
# that exists but omits the current OS key is a hard error, so the Gazebo,
# sdformat, and zenoh groups, which carry no ubuntu 22.04 entries because
# those projects are not buildable there, are queried only on the other
# bases.
RUN --mount=type=cache,target=/var/cache/apt,id=${APT_VAR_CACHE_ID},sharing=locked                                      \
    --mount=type=cache,target=/var/lib/apt/lists,id=${APT_LIST_CACHE_ID},sharing=locked                                 \
    --mount=type=bind,src=external/infraCommons/tools/extractDependencies.sh,dst=/tmp/tools/extractDependencies.sh,ro   \
    --mount=type=bind,src=systemDependencies.json,dst=/tmp/systemDependencies.json,ro                                   \
    apt-get update &&                                                                                                   \
    DEP_GROUPS="Compilers                                                                                               \
                AbseilExternalProject                                                                                   \
                ArduPilotExternalProject                                                                                \
                BoostExternalProject                                                                                    \
                CapnprotoExternalProject                                                                                \
                CeresSolverExternalProject                                                                              \
                Eigen3ExternalProject                                                                                   \
                FlatBuffersExternalProject                                                                              \
                GFlagsExternalProject                                                                                   \
                GlogExternalProject                                                                                     \
                GoogleTestExternalProject                                                                               \
                GsoapExternalProject                                                                                    \
                NlohmannJsonExternalProject                                                                             \
                OatppExternalProject                                                                                    \
                OatppWebSocketExternalProject                                                                           \
                OgreExternalProject                                                                                     \
                OnnxRuntimeExternalProject                                                                              \
                OpenCVExternalProject                                                                                   \
                ProtobufExternalProject                                                                                 \
                Python3ExternalProject                                                                                  \
                PythonBuildVenvExternalProject                                                                          \
                PyTorchExternalProject                                                                                  \
                SfmlExternalProject                                                                                     \
                SpdLogExternalProject                                                                                   \
                SuiteSparseExternalProject                                                                              \
                TorchTensorRTExternalProject                                                                            \
                TorchVisionExternalProject                                                                              \
                VTKExternalProject" &&                                                                                  \
    if [[ "${OS_BASE}" != *ubuntu-22-04* ]]; then                                                                       \
      DEP_GROUPS+=" ArduPilotGazeboExternalProject                                                                      \
                    GazeboExternalProject                                                                               \
                    GzCmakeExternalProject                                                                              \
                    GzCommonExternalProject                                                                             \
                    GzFuelToolsExternalProject                                                                          \
                    GzGuiExternalProject                                                                                \
                    GzLaunchExternalProject                                                                             \
                    GzMathExternalProject                                                                               \
                    GzMsgsExternalProject                                                                               \
                    GzPhysicsExternalProject                                                                            \
                    GzPluginExternalProject                                                                             \
                    GzRenderingExternalProject                                                                          \
                    GzSensorsExternalProject                                                                            \
                    GzSimExternalProject                                                                                \
                    GzToolsExternalProject                                                                              \
                    GzTransportExternalProject                                                                          \
                    GzUtilsExternalProject                                                                              \
                    SdformatExternalProject                                                                             \
                    ZenohCExternalProject                                                                               \
                    ZenohCppExternalProject";                                                                           \
    fi &&                                                                                                               \
    apt-get install -y --no-install-recommends                                                                          \
      $(sh /tmp/tools/extractDependencies.sh "${DEP_GROUPS}" /tmp/systemDependencies.json)

# apt.llvm.org's libomp-N-dev packages all Provide and Conflict on the
# virtual package libomp-x.y-dev, so only one major can be installed at a
# time. We pick libomp-22-dev (matches clang-22's resource dir natively)
# and expose its omp.h to clang-21. The runtime libomp.so comes from
# /usr/lib/llvm-22 via linker flags in linux-clang-21.cmake.
# Register the newest installed GNU compilers as the defaults for the unversioned names.
RUN gnu=$(ls /usr/bin | grep -E '^gcc-[0-9]+$' | sort -V | tail -n 1 | cut -d- -f2) &&              \
    update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-${gnu} 100                          \
      --slave /usr/bin/g++ g++ /usr/bin/g++-${gnu}                                                  \
      --slave /usr/bin/gfortran gfortran /usr/bin/gfortran-${gnu} &&                                \
    update-alternatives --install /usr/bin/cc cc /usr/bin/gcc 100 &&                                \
    update-alternatives --install /usr/bin/c++ c++ /usr/bin/g++ 100

# Register the newest installed LLVM compilers as the defaults for the unversioned clang names.
RUN llvm=$(ls /usr/bin | grep -E '^clang-[0-9]+$' | sort -V | tail -n 1 | cut -d- -f2) &&           \
    update-alternatives --install /usr/bin/clang clang /usr/bin/clang-${llvm} 100                   \
      --slave /usr/bin/clang++ clang++ /usr/bin/clang++-${llvm}                                     \
      --slave /usr/bin/flang flang /usr/bin/flang-${llvm}

# zenoh-c's build drives the system cargo. Where the distro's unversioned rust is too old for
# zenoh's crate graph, systemDependencies.json installs a versioned toolchain instead (ubuntu
# 24.04: cargo-1.91/rustc-1.91, since its rust 1.75 predates the edition2024 crates zenoh pulls
# in). Register the newest versioned rust, when one is installed, as the default for the
# unversioned names; bases whose unversioned rust is current install no versioned one and skip
# this.
RUN rust=$(ls /usr/bin | grep -E '^rustc-1\.[0-9]+$' | sort -V | tail -n 1 | cut -d- -f2 || true) && \
    if [ -n "${rust}" ]; then                                                                       \
      update-alternatives --install /usr/bin/rustc rustc /usr/bin/rustc-${rust} 100 &&              \
      update-alternatives --install /usr/bin/cargo cargo /usr/bin/cargo-${rust} 100;                \
    fi

RUN ln -s /usr/lib/llvm-22/lib/clang/22/include/omp.h                                                                   \
          /usr/lib/llvm-21/lib/clang/21/include/omp.h
