[![docker-image](https://github.com/ajakhotia/robotFarm/actions/workflows/docker-image.yaml/badge.svg)](https://github.com/ajakhotia/robotFarm/actions/workflows/docker-image.yaml)

# robotFarm

CMake superbuild compiling CUDA-enabled C++ robotics libraries (`OpenCV`, `Gazebo`, `ArduPilot`
SITL, `PyTorch`, `TensorRT`, `OGRE`, `OGRE-Next`, `Ceres`, `Open3D`) and matching `+robotfarm`
Python wheels into one prefix (`/opt/robotFarm`), published as Ubuntu 24.04 and 26.04 container
images ([MIT license](LICENSE)).

## Quick Reference

| Task | Docker | Native |
|---|---|---|
| [Update repository and environment](#31-keeping-up-to-date) | `git pull && git submodule update --init && docker pull ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:latest` | `git pull && git submodule update --init` |
| [Consume prebuilt stack](#32-consuming-prebuilt-images) | `FROM ghcr.io/ajakhotia/robotfarm/<os>/deploy:<tag>` or `COPY --from=... /opt/robotFarm /opt/robotFarm` | `-DCMAKE_PREFIX_PATH="${HOME}/opt/robotFarm"` |
| [Build full stack](#33-building-locally) | `bash scripts/normalize_repo_permissions.sh && PLATFORMS=linux/amd64 docker buildx bake --load ubuntu-26-04-deploy` | [Section 2.1.10](#2110-configure-install-system-packages-and-build) |
| [Build a subset of recipes](#42-customizing-the-cmake-superbuild) | [Section 4.1.1](#411-build-the-base-or-deploy-image) | `-DROBOT_FARM_REQUESTED_BUILD_LIST="<recipe>;..."` |
| [Verify CMake and wheel outputs](#34-checking-changes) | [Section 3.4](#34-checking-changes) | [Section 3.4](#34-checking-changes) |

## 0. Developer Access and Tools

Set up GitHub access on your development machine before cloning the repository or starting the
[one-time setup](#2-one-time-setup).

### 0.1 Set up GitHub SSH access

Follow GitHub's [SSH connection guide](https://docs.github.com/en/authentication/connecting-to-github-with-ssh)
to check for an existing key, generate a key if needed, load it into your SSH agent, add the public
key to your GitHub account, and test the connection.

### 0.2 Set up SSH commit signing (optional)

To have GitHub verify your commit signatures,
[add an SSH signing key to your GitHub account](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account),
then follow the SSH instructions for
[telling Git about your signing key](https://docs.github.com/en/authentication/managing-commit-signature-verification/telling-git-about-your-signing-key).
GitHub requires the public key to be registered for signing even if it is already registered for
authentication.

### 0.3 Set up an IDE (optional)

Choose your preferred editor or integrated development environment (IDE).

#### 0.3.1 Visual Studio Code

Install Microsoft's official [Snap package](https://code.visualstudio.com/docs/setup/linux#_snap),
which updates automatically:

```bash
sudo snap install code --classic
```

Follow the [CMake Tools setup guide](https://code.visualstudio.com/docs/cpp/cmake-linux) to
configure C++ and CMake support.

#### 0.3.2 CLion

Install CLion from the [Snap Store](https://snapcraft.io/clion):

```bash
sudo snap install clion --classic
```

Follow the [quick start guide](https://www.jetbrains.com/help/clion/quick-start-guide.html) to
configure CLion.

#### 0.3.3 Another editor or IDE

Follow your editor's installation and language-support documentation.

After cloning the repository and completing the one-time setup, open the repository root in your
IDE.

## 1. Architecture and Libraries

```mermaid
flowchart LR
    classDef inputNode fill: #1e293b, stroke: #94a3b8, color: #f8fafc, stroke-width: 1.5px
    classDef buildNode fill: #172554, stroke: #60a5fa, color: #eff6ff, stroke-width: 1.5px
    classDef prefixNode fill: #14532d, stroke: #4ade80, color: #f0fdf4, stroke-width: 1.5px
    classDef imageNode fill: #78350f, stroke: #fbbf24, color: #fffbeb, stroke-width: 1.5px

    Deps["systemDependencies.json<br/>(OS packages per recipe)"]:::inputNode
    Recipes["externalProjects/*.cmake<br/>+ patches/*.patch"]:::inputNode

    subgraph Superbuild["CMake Superbuild (gnu-shared / clang-shared)"]
        direction TB
        Base["base stage / Host Toolchains<br/>(GCC 15, Clang 22, CUDA 13, Python 3.14)"]:::buildNode
        Compile["ExternalProject DAG<br/>(throw-away-deploy)"]:::buildNode
        Base --> Compile
    end

    subgraph Prefix["/opt/robotFarm"]
        direction TB
        Cpp["include/ + lib/ + bin/<br/>(CMake *Config.cmake, SITL, Gazebo)"]:::prefixNode
        Wheels["share/robotFarm/wheels/<br/>(+robotfarm wheels + constraints.txt)"]:::prefixNode
        Manifest["systemDependencies.txt<br/>(flattened OS package union)"]:::prefixNode
    end

    Deploy["ghcr.io/ajakhotia/robotfarm/&lt;os&gt;/deploy<br/>(CMAKE_PREFIX_PATH=/opt/robotFarm)"]:::imageNode

    Deps --> Base
    Recipes --> Compile
    Compile --> Prefix
    Prefix --> Deploy

    style Superbuild fill: #0c192c, stroke: #38bdf8, color: #f0f9ff, stroke-width: 1.5px
    style Prefix fill: #052e16, stroke: #4ade80, color: #f0fdf4, stroke-width: 1.5px
```

Each file in [externalProjects/](externalProjects) defines one recipe (`<Name>ExternalProject`),
resolves dependency order automatically, and installs standard CMake package configs (`find_package`
with zero lock-in) alongside Python 3.14 `+robotfarm` wheels:

| Domain | Libraries |
|---|---|
| Math and optimization | Eigen, Ceres Solver, SuiteSparse, cuDSS |
| Vision and graphics | OpenCV (with contrib and CUDA), Open3D, VTK, OGRE, OGRE-Next, OpenSceneGraph, Assimp, libavif |
| Machine learning | PyTorch, torchvision, Triton, TensorRT, Torch-TensorRT, ONNX, ONNX Runtime |
| Simulation | Gazebo (`gz-sim` and its libraries), DART, FCL, SDFormat, ArduPilot SITL and its Gazebo plugin |
| Geospatial | GDAL |
| Messaging and serialization | Protocol Buffers, FlatBuffers, RapidJSON, msgpack-cxx, Cap'n Proto, Zenoh (C and C++), gSOAP, Oat++ |
| Foundations | Abseil, Boost, fmt, gflags, glog, GoogleTest, spdlog, nlohmann/json, SFML, Python 3 |

## 2. One-Time Setup

Prerequisite: a Linux development machine running Ubuntu 24.04 or Ubuntu 26.04 (with an NVIDIA GPU
and working `nvidia-smi` when running CUDA or Gazebo workloads), with this repository cloned
locally. Run every command below from the repository root.

`robotFarm` can be consumed and tested through Docker images or built natively from source on the
host. Complete sections [2.1.1](#211-initialize-the-submodules) through
[2.1.6](#216-pull-the-prebuilt-deploy-image) for the Dockerized setup. To build natively on the host
as well, first complete those Dockerized setup steps, then additionally follow
[2.1.7](#217-register-compiler-and-cuda-apt-sources) through
[2.1.10](#2110-configure-install-system-packages-and-build).

### 2.1 Provision Developer Machine

#### 2.1.1 Initialize the submodules

Fetch the direct `infraCommons` submodule without recursing into nested submodules:

```bash
git submodule update --init
```

#### 2.1.2 Install Docker and host tools

Install Docker, Buildx, the GitHub CLI, `curl`, and `jq`:

```bash
sudo apt-get update &&                                                                             \
sudo apt-get install -y --no-install-recommends                                                    \
  ca-certificates curl docker-buildx-plugin docker.io gh gnupg jq
```

#### 2.1.3 Grant Docker access

Add your user to the `docker` group and restart the daemon:

```bash
sudo usermod -aG docker "${USER}" &&                                                               \
sudo systemctl restart docker
```

**Log out and back in now.** The remaining steps need the new group membership.

#### 2.1.4 Authenticate Docker with GHCR

Run this in an OS-native terminal rather than an IDE terminal so `gh` can open your browser and
grant Docker access to GHCR images and shared build caches:

```bash
mkdir -p "${HOME}/.docker" &&                                                                      \
(umask 077 && cat "${HOME}/.docker/config.json" 2>/dev/null |                                      \
  jq -s '(.[0] // {}) | .credHelpers["ghcr.io"] = ""' >| "${HOME}/.docker/config.json.new") &&     \
mv "${HOME}/.docker/config.json.new" "${HOME}/.docker/config.json" &&                              \
if gh auth status -h github.com >/dev/null 2>&1; then                                              \
  gh auth refresh -h github.com -s write:packages,read:packages;                                   \
else                                                                                               \
  gh auth login --web -h github.com -s write:packages,read:packages;                               \
fi &&                                                                                              \
gh auth token | docker login ghcr.io -u "$(gh api user -q .login)" --password-stdin
```

#### 2.1.5 Create the Buildx builder

Create the `robotfarm-buildkit-builder` `docker-container` Buildx builder with bounded cache storage
so local Bake builds can import CI's registry caches. Rerunning this keeps the builder's cache:

```bash
mkdir -p "${HOME}/.trusk" &&                                                                       \
printf '%s\n' '[worker.oci]' '  maxUsedSpace = "40%"' '  minFreeSpace = "5GB"'                     \
  >| "${HOME}/.trusk/buildkitd.toml" &&                                                            \
(docker buildx rm --keep-state robotfarm-buildkit-builder 2>/dev/null || true) &&                  \
docker buildx create --name robotfarm-buildkit-builder --driver docker-container --use             \
  --bootstrap --buildkitd-config "${HOME}/.trusk/buildkitd.toml"
```

#### 2.1.6 Pull the prebuilt deploy image

Pull the prebuilt Ubuntu 26.04 `deploy` image published by CI on `main`:

```bash
docker pull ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:latest
```

Pull the Ubuntu 24.04 `deploy` image instead when targeting Ubuntu 24.04:

```bash
docker pull ghcr.io/ajakhotia/robotfarm/ubuntu-24-04/deploy:latest
```

#### 2.1.7 Register compiler and CUDA apt sources

> [!NOTE]
> Steps [2.1.7](#217-register-compiler-and-cuda-apt-sources) through
> [2.1.10](#2110-configure-install-system-packages-and-build) are only needed if you want to build
> `robotFarm` natively on the host machine. If you are building or consuming Docker images only,
> skip ahead to [3. Development Workflow](#3-development-workflow).

Register the upstream `gnu`, `llvm`, `nvidia`, and `kitware` apt sources (plus `deadsnakes` on
Ubuntu 24.04 for Python 3.14):

```bash
sudo apt-get update &&                                                                             \
sudo apt-get install -y --no-install-recommends                                                    \
  ca-certificates curl gnupg jq software-properties-common &&                                      \
sudo bash external/infraCommons/tools/apt/addAptSources.sh -y &&                                   \
if [[ "$(. /etc/os-release && echo "${VERSION_ID}")" == 24.04 ]]; then                             \
  sudo bash external/infraCommons/tools/apt/addAptSources.sh -y deadsnakes;                        \
fi
```

#### 2.1.8 Install build tools and compilers

Install the `Basics`, `Compilers`, and `PythonBuildVenvExternalProject` packages declared in
[systemDependencies.json](systemDependencies.json):

```bash
sudo apt-get update &&                                                                             \
sudo apt-get install -y --no-install-recommends                                                    \
  $(sh external/infraCommons/tools/extractDependencies.sh                                          \
      "Basics Compilers PythonBuildVenvExternalProject" systemDependencies.json)
```

Install [`uv`](https://docs.astral.sh/uv/), which builds and installs the Python wheels:

```bash
sudo snap install astral-uv --classic
```

#### 2.1.9 Register unversioned compiler names

Register GCC 15 and Clang 22 as the default unversioned compilers so CMake's toolchain detection
selects them:

```bash
sudo update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-15 100                            \
  --slave /usr/bin/g++ g++ /usr/bin/g++-15                                                         \
  --slave /usr/bin/gfortran gfortran /usr/bin/gfortran-15 &&                                       \
sudo update-alternatives --install /usr/bin/cc cc /usr/bin/gcc 100 &&                              \
sudo update-alternatives --install /usr/bin/c++ c++ /usr/bin/g++ 100 &&                            \
sudo update-alternatives --install /usr/bin/clang clang /usr/bin/clang-22 100                      \
  --slave /usr/bin/clang++ clang++ /usr/bin/clang++-22                                             \
  --slave /usr/bin/flang flang /usr/bin/flang-22
```

> [!WARNING]
> **NEVER USE** a `/usr/bin/nvcc` symlink. `nvcc` locates its CUDA toolkit relative to the path it
> is invoked through, and CMake searches the directory of the C/C++ compiler (`/usr/bin`) before
> `PATH`, so a symlink in `/usr/bin` breaks `enable_language(CUDA)`. Put `/usr/local/cuda/bin` on
> `PATH` or pass `-DCMAKE_CUDA_COMPILER=/usr/local/cuda/bin/nvcc` instead.

#### 2.1.10 Configure, install system packages, and build

Configure the superbuild into `<build_dir>` targeting `<install_prefix>` (which also writes the
resolved OS package list to `<build_dir>/systemDependencies.txt`):

```bash
PATH="/usr/local/cuda/bin:${PATH}" cmake --preset gnu-shared                                       \
  -S .                                                                                             \
  -B <build_dir>                                                                                   \
  -DCMAKE_CUDA_ARCHITECTURES="<cuda_archs>"                                                        \
  -DCMAKE_INSTALL_PREFIX="<install_prefix>"
```

- `<build_dir>` -> Writable build directory (for example `/tmp/robotFarm-build`).
- `<cuda_archs>` -> Target CUDA compute capabilities (`all-major` for a portable build, or a
  machine-specific capability such as `89` or `120`).
- `<install_prefix>` -> Destination prefix (for example `"${HOME}/opt/robotFarm"` or `"${HOME}/usr"`).

Install the OS packages required by the configured recipe closure:

```bash
sudo apt-get update &&                                                                             \
sudo apt-get install -y --no-install-recommends $(cat <build_dir>/systemDependencies.txt)
```

- `<build_dir>` -> Same build directory passed to `cmake --preset gnu-shared` above.

Compile and install into `<install_prefix>`, capping inner compile jobs to one per 4 GiB of RAM:

```bash
memoryJobs=$(awk '/MemTotal/ {printf "%.0f", $2 / (4 * 1024 * 1024)}' /proc/meminfo) &&             \
cores=$(nproc) &&                                                                                   \
jobs=$(( memoryJobs < cores ? memoryJobs : cores )) &&                                              \
jobs=$(( jobs > 0 ? jobs : 1 )) &&                                                                  \
PATH="/usr/local/cuda/bin:${PATH}"                                                                  \
  CMAKE_BUILD_PARALLEL_LEVEL="${jobs}" CARGO_BUILD_JOBS="${jobs}" JOBS="${jobs}" MAX_JOBS="${jobs}" \
  cmake --build <build_dir> --parallel 1
```

- `<build_dir>` -> Same build directory passed to `cmake --preset gnu-shared` above.

## 3. Development Workflow

### 3.1 Keeping Up to Date

#### 3.1.1 Update the repository

Pull the latest commits and synchronize `external/infraCommons`:

```bash
git pull &&                                                                                        \
git submodule update --init
```

#### 3.1.2 Pull the latest image from CI's registry

Pull the latest `deploy` image published on `main` (or replace `:latest` with `:<branch-slug>` when
inspecting a pull request build):

```bash
docker pull ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:latest
```

### 3.2 Consuming Prebuilt Images

CI publishes two images per Ubuntu release (`<os>` is `ubuntu-24-04` or `ubuntu-26-04`):

| Image | Contents |
|---|---|
| `ghcr.io/ajakhotia/robotfarm/<os>/base` | OS packages, CUDA 13, GCC 15, Clang 22, Python 3.14, and `uv` |
| `ghcr.io/ajakhotia/robotfarm/<os>/deploy` | `base` plus `/opt/robotFarm` (`CMAKE_PREFIX_PATH=/opt/robotFarm`) |

`deploy` is compiled with the `gnu-shared` preset for CUDA architectures `75-real;89-real;90` (with
PTX on `90` for newer GPUs). Consume it in a downstream Dockerfile either directly via `FROM` or by
copying `/opt/robotFarm` onto a matching Ubuntu base that installs the OS packages in
`/opt/robotFarm/systemDependencies.txt`:

```dockerfile
FROM ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:3.0.0

# Or copy /opt/robotFarm onto your own base image on the same Ubuntu release:
COPY --from=ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:3.0.0 /opt/robotFarm /opt/robotFarm
```

Configure any CMake project against `/opt/robotFarm` using standard `find_package`:

```cmake
find_package(OpenCV REQUIRED)
target_link_libraries(myApp PRIVATE opencv_core opencv_imgproc)
```

### 3.3 Building Locally

#### 3.3.1 Validate Dockerfile and Bake definitions

Run BuildKit's static linter and Bake evaluation without compiling C++ targets:

```bash
bash scripts/normalize_repo_permissions.sh &&                                                      \
docker buildx bake --print > /dev/null &&                                                          \
docker buildx bake --call=check
```

#### 3.3.2 Build and load a single OS deploy image

Build `ubuntu-26-04-deploy` into local Docker, reusing unchanged layers from GHCR:

```bash
bash scripts/normalize_repo_permissions.sh &&                                                      \
PLATFORMS=linux/amd64 docker buildx bake --load ubuntu-26-04-deploy
```

### 3.4 Checking Changes

#### 3.4.1 Verify CMake `find_package` resolution

Verify that every `*Config.cmake` and `*-config.cmake` package installed in `/opt/robotFarm`
resolves cleanly via `find_package(... REQUIRED)` inside `<image>` (excluding `Ceres`, which is
checked separately below because its bundled `FindSuiteSparse` clashes with SuiteSparse's config):

```bash
docker run --rm --init <image> bash -euo pipefail -c '                                                                                                                 \
  tmp=$(mktemp -d) &&                                                                                                                                                  \
  names=$(find /opt/robotFarm -name "*Config.cmake" -o -name "*-config.cmake" |                                                                                        \
    sed -E "s|.*/||; s/(-config|Config)\\.cmake$//" | sort -u | grep -vx Ceres | paste -sd ";") &&                                                                     \
  printf "cmake_minimum_required(VERSION 3.27)\nproject(check)\nforeach(p %s)\n  find_package(\${p} REQUIRED)\nendforeach()\n" "${names}" > "${tmp}/CMakeLists.txt" && \
  cmake -S "${tmp}" -B "${tmp}/build"'
```

- `<image>` -> Built `deploy` image to verify (for example
  `ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:local`).

Verify `Ceres` separately:

```bash
docker run --rm --init <image> bash -euo pipefail -c '                                                                       \
  tmp=$(mktemp -d) &&                                                                                                        \
  printf "cmake_minimum_required(VERSION 3.27)\nproject(check)\nfind_package(Ceres REQUIRED)\n" > "${tmp}/CMakeLists.txt" && \
  cmake -S "${tmp}" -B "${tmp}/build"'
```

- `<image>` -> Built `deploy` image to verify.

#### 3.4.2 Verify Python wheel conflict freedom

Run [tools/checkWheelConflicts.py](tools/checkWheelConflicts.py) inside `<image>` to verify that
installing representative PyPI consumers alongside `/opt/robotFarm/share/robotFarm/wheels` never
pulls a duplicate shared library or conflicting C++ symbol set:

```bash
docker run --rm --init -v "${PWD}/tools:/tools:ro" <image>                                         \
  python3.14 /tools/checkWheelConflicts.py ultralytics open3d onnx
```

- `<image>` -> Built `deploy` image to verify.

## 4. Details

### 4.1 Building Docker Images with Bake

[docker-bake.hcl](docker-bake.hcl) builds [docker/ubuntu.dockerfile](docker/ubuntu.dockerfile)
across `ubuntu-24-04` and `ubuntu-26-04`:

| Stage | Contents |
|---|---|
| `base` | OS packages and compiler toolchains (`gcc-15`, `clang-22`, `cuda-toolkit-13`, `python3.14`, `uv`) |
| `throw-away-deploy` | Ephemeral superbuild compilation tree producing `/opt/robotFarm` |
| `deploy` | `base` plus `/opt/robotFarm` (`CMAKE_PREFIX_PATH=/opt/robotFarm`), with zero source or build trees |

Targets are named `<os>-<stage>`, such as `ubuntu-26-04-deploy`. Images are named
`ghcr.io/ajakhotia/robotfarm/<os>/<stage>:<tag>`.

| Variable | Default | Effect |
|---|---|---|
| `PLATFORMS` | Host architecture locally; `linux/amd64` on CI | Target platform (`linux/amd64` or `linux/arm64`) |
| `TAG` | `local` | Tag of a local build (`<REGISTRY>/<os>/<stage>:<TAG>`) |
| `REGISTRY` | `ghcr.io/ajakhotia/robotfarm` | Image registry prefix |
| `CACHE_REGISTRY` | `ghcr.io/ajakhotia/robotfarm` | Shared layer-cache registry prefix |
| `CACHE_FROM` | `true` | `false` skips reading GHCR layer caches when offline |
| `CACHE_BRANCH` | Current CI branch, or `main` locally | Branch whose cache slot is read first and written when `PUSH_CACHE=true` |
| `PUSH_CACHE` | `false` | `true` uploads layers to `CACHE_BRANCH`'s local cache slot (requires a single platform in `PLATFORMS`) |

CI tags images with the commit SHA, adds the sanitized branch slug (`ajakhotia-docker-bake`) on
pull requests and non-default branches, adds `latest` on `main`, and adds `<version>` and
`<major>.<minor>` on `v<version>` tags (`3.0.0` and `3.0`). Always run
`scripts/normalize_repo_permissions.sh` before `docker buildx bake` so git-tracked file modes match
CI's bind-mount cache checksums.

#### 4.1.1 Build the base or deploy image

Build and load `ubuntu-26-04-base`:

```bash
bash scripts/normalize_repo_permissions.sh &&                                                      \
PLATFORMS=linux/amd64 docker buildx bake --load ubuntu-26-04-base
```

Build and load `ubuntu-24-04-deploy`:

```bash
bash scripts/normalize_repo_permissions.sh &&                                                      \
PLATFORMS=linux/amd64 docker buildx bake --load ubuntu-24-04-deploy
```

#### 4.1.2 Push a development image

Push an image under your own tag:

```bash
bash scripts/normalize_repo_permissions.sh &&                                                      \
PLATFORMS=linux/amd64 TAG=<tag> docker buildx bake --push ubuntu-26-04-deploy
```

- `<tag>` -> A tag of your own, such as `local-<name>`.

**NEVER USE** tags reserved for CI:
- A commit SHA.
- An active CI branch slug (`<branch-slug>`).
- `latest`.
- A version number.

#### 4.1.3 Upload layers to the shared developer cache

Upload layers to the current branch's local cache slot on GHCR when other machines on that branch
need layers that CI has not built:

```bash
bash scripts/normalize_repo_permissions.sh &&                                                      \
PLATFORMS=linux/amd64 CACHE_BRANCH="$(git branch --show-current)" PUSH_CACHE=true                  \
  docker buildx bake ubuntu-26-04-deploy
```

### 4.2 Customizing the CMake Superbuild

[CMakePresets.json](CMakePresets.json) provides `gnu-shared` and `clang-shared` (`Ninja`,
`Release`, `BUILD_SHARED_LIBS=ON`, `/opt/robotFarm`, and the system's unversioned GNU or Clang
toolchain). Without a preset, `robotFarm` defaults to static archives (`BUILD_SHARED_LIBS=OFF`). To
pin an explicit compiler version, pass a toolchain file from
[external/infraCommons/cmake/toolchains](external/infraCommons/cmake/toolchains) (such as
`linux-gnu-15.cmake` or `linux-clang-22.cmake`) via `-DCMAKE_TOOLCHAIN_FILE`.

Every non-`ROBOT_FARM_*` `-D` cache entry passed to the top-level configure is forwarded
automatically to every external project. Superbuild-specific knobs:

- `-DROBOT_FARM_REQUESTED_BUILD_LIST="Eigen3ExternalProject;OpenCVExternalProject"` -> Build only
  the named recipes and their transitive dependencies.
- `-DROBOT_FARM_SKIP_<Project>=ON` -> Exclude an optional recipe, such as
  `-DROBOT_FARM_SKIP_OpenCVContribExternalProject=ON` for OpenCV without contrib/CUDA modules.
- `-DROBOT_FARM_SKIP_Python3ExternalProject=OFF` -> Compile CPython from source instead of using the
  system `python3.14`.
- `-DROBOT_FARM_PYTHON_EXECUTABLE=/path/to/python3.14` -> Override the Python interpreter all
  wheel-producing recipes target (defaults to `python3.14`).
- `-DROBOT_FARM_DOWNLOAD_DIR=<dir>` -> Keep downloaded source archives in `<dir>`, so later builds
  reuse them (defaults to the build directory).
- `-DOPENCV_ENABLE_NONFREE=ON` -> Enable OpenCV's patent-encumbered algorithms (check their
  licences before distributing).
- `-DROBOT_FARM_<NAME>_URL=<url>` (or `_GIT_TAG`) -> Override the upstream source archive or Git ref
  of a recipe (version-gated patches under [patches/](patches) are skipped automatically when the
  version is overridden).

When a downstream project compiles a `robotFarm` subset inside its own Dockerfile, seed its
`robotFarmDependencies` group in `systemDependencies.json` from the `<build_dir>/systemDependencies.txt`
file generated by configuring that exact `ROBOT_FARM_REQUESTED_BUILD_LIST` closure.

### 4.3 Python Wheelhouse and Constraints

Every library with Python bindings also installs a wheel under
`<install_prefix>/share/robotFarm/wheels` compiled against the C++ and CUDA libraries in
`<install_prefix>`:

| Wheels | Built from |
|---|---|
| `torch`, `torchvision`, `triton` | PyTorch and torchvision with CUDA, cuDNN, and NCCL; Triton at the version PyTorch pins |
| `tensorrt`, `torch-tensorrt`, `onnxruntime`, `onnx` | TensorRT Python bindings, Torch-TensorRT, Microsoft's `onnxruntime-gpu`, ONNX |
| `opencv-python`, `vtk`, `open3d`, `ogre-python` | OpenCV `cv2`, VTK, headless Open3D, OGRE 14 |
| `gz-math9`, `gz-msgs12`, `gz-transport15`, `gz-sim10`, `sdformat16` | Gazebo Jetty Python bindings |
| `dartpy` | DART with its OpenSceneGraph viewer |
| `GDAL`, `pillow` | GDAL (`osgeo`), Pillow with AVIF through libavif |
| `protobuf`, `flatbuffers`, `pycapnp`, `eclipse-zenoh` | Bindings matching the `protoc`, `flatc`, `capnp`, and `zenoh-c` in `<install_prefix>` |

Each wheel carries the PyPI distribution name and upstream version with local version label
`+robotfarm` (for example `5.1.0+robotfarm`). Compatibility shim wheels alias
`opencv-python-headless`, `opencv-contrib-python`, and `opencv-contrib-python-headless` to
`opencv-python`, and `onnxruntime-gpu` to `onnxruntime`. Installing with `constraints.txt` ensures
transitive dependencies resolve to `robotFarm`'s wheels rather than downloading conflicting binary
wheels from PyPI.

#### 4.3.1 Install packages with `pip`

Pass `--find-links` and `--constraint` pointing at the wheelhouse:

```bash
pip install                                                                                        \
  --find-links /opt/robotFarm/share/robotFarm/wheels                                               \
  --constraint /opt/robotFarm/share/robotFarm/wheels/constraints.txt                               \
  torch ultralytics open3d
```

#### 4.3.2 Configure `uv` with the flat wheelhouse

Export `UV_FIND_LINKS` and `UV_CONSTRAINT` (or register `/opt/robotFarm/share/robotFarm/wheels` as a
`format = "flat"` index in `pyproject.toml` or `~/.config/uv/uv.toml`):

```toml
[[tool.uv.index]]
name = "robotfarm"
url = "/opt/robotFarm/share/robotFarm/wheels"
format = "flat"
```

The wheels link dynamically against `<install_prefix>/lib` and the OS/NVIDIA apt packages rather
than bundling duplicate shared libraries, so use them on the Ubuntu release and Python minor version
(`python3.14`) they were built for.

### 4.4 Upgrading Pinned OS Images

#### 4.4.1 Inspect upstream Ubuntu digests

Print the current multi-architecture manifest digests for Ubuntu 24.04 and Ubuntu 26.04:

```bash
docker buildx imagetools inspect ubuntu:24.04 | grep Digest &&                                     \
docker buildx imagetools inspect ubuntu:26.04 | grep Digest
```

Update `OS_IMAGES` in [docker-bake.hcl](docker-bake.hcl) with the new digests; updating an entry
invalidates `base` and recompiles the superbuild for that Ubuntu release.
