[![docker-image](https://github.com/ajakhotia/robotFarm/actions/workflows/docker-image.yaml/badge.svg)](https://github.com/ajakhotia/robotFarm/actions/workflows/docker-image.yaml)

# 🚜 robotFarm

**One command builds the C++ and Python stack your robotics project needs.**

robotFarm is a CMake super build. It downloads each library's source, builds the libraries in
dependency order with CUDA enabled, and installs them into one prefix, alongside Python wheels of
their bindings. Use it when the apt versions are too old, when you need CUDA builds, or when every
machine on a team should carry the same stack.

> 🐧 **Linux only.** Needs C, C++, Fortran, and CUDA (13 or newer) compilers. Tested on
> Ubuntu 24.04 and 26.04, amd64 and arm64. [MIT license](LICENSE).

- **No lock-in**: your project stays a plain `find_package` client.

  ```cmake
  # Configure your project with -DCMAKE_PREFIX_PATH=/opt/robotFarm and use the libraries as usual.
  find_package(OpenCV REQUIRED)
  target_link_libraries(myApp PRIVATE opencv_core opencv_imgproc)
  ```

- **Hands-off**: build order resolves automatically, and the system packages each library needs
  are computed for you.
- **Auditable**: each library's version and feature flags live in one short recipe under
  [externalProjects/](externalProjects).

## 📚 Libraries

| Domain | Libraries |
|---|---|
| Math and optimization | Eigen, Ceres Solver, SuiteSparse, cuDSS |
| Vision and graphics | OpenCV (with contrib and CUDA), Open3D, VTK, OGRE, OGRE-Next, Assimp |
| Machine learning | PyTorch, torchvision, Triton, TensorRT, Torch-TensorRT, ONNX, ONNX Runtime |
| Simulation | Gazebo (gz-sim and its libraries), SDFormat, ArduPilot SITL and its Gazebo plugin |
| Messaging and serialization | Protocol Buffers, FlatBuffers, RapidJSON, Cap'n Proto, Zenoh (C and C++), gSOAP, Oat++ |
| Foundations | Abseil, Boost, gflags, glog, GoogleTest, spdlog, nlohmann/json, SFML, Python 3 |

Each recipe in [externalProjects/](externalProjects) is one project; its file name is the name
the build options use.

## ⚡ Quick start

### 📦 Prebuilt images

CI publishes two multi-arch images per Ubuntu version:

| Image | Contents |
|---|---|
| `ghcr.io/ajakhotia/robotfarm/<os>/deploy` | robotFarm in `/opt/robotFarm`, with `CMAKE_PREFIX_PATH` set |
| `ghcr.io/ajakhotia/robotfarm/<os>/base` | the compilers and every system package robotFarm builds against |

`<os>` is `ubuntu-24-04` or `ubuntu-26-04`. Tags are `latest` (main), the sanitized branch slug
(`ajakhotia-docker-bake`) on pull requests and non-default branches, the release version (`3.0.0`,
`3.0`), and `<commit>`. The deploy images are built with the `gnu-shared` [preset](#presets) for
CUDA architectures 75, 89 and 90, with PTX for newer GPUs.

```dockerfile
FROM ghcr.io/ajakhotia/robotfarm/ubuntu-24-04/deploy:3.0.0

# or, onto a base of your own on the same Ubuntu version:
COPY --from=ghcr.io/ajakhotia/robotfarm/ubuntu-24-04/deploy:3.0.0 /opt/robotFarm /opt/robotFarm
```

A copied tree needs the runtime packages listed in `/opt/robotFarm/systemDependencies.txt`.

### 🐳 Building the images

[docker-bake.hcl](docker-bake.hcl) over [docker/ubuntu.dockerfile](docker/ubuntu.dockerfile) is
the one recipe CI runs. It reads the build cache CI publishes, so an unchanged image is pulled
rather than rebuilt; that needs a `docker-container` builder:

```shell
bash scripts/normalize_repo_permissions.sh &&                                                      \
PLATFORMS=linux/amd64 docker buildx bake --load ubuntu-26-04-deploy
```

The header of `docker-bake.hcl` lists every knob. A cold build of everything takes many hours.

## 🐢 Building from source

[docker/ubuntu.dockerfile](docker/ubuntu.dockerfile) is the working reference for a host setup.

```shell
export SOURCE_TREE=/tmp/robotFarm            # temporary is fine
export BUILD_TREE=/tmp/robotFarm-build       # temporary is fine
export INSTALL_TREE=${HOME}/opt/robotFarm    # keep this one

git clone https://github.com/ajakhotia/robotFarm.git ${SOURCE_TREE}
git -C ${SOURCE_TREE} submodule update --init
cd ${SOURCE_TREE}
```

### 🔧 Tools and compilers

Register the vendor apt sources (gnu, llvm, nvidia, kitware), then install the basic tools and
compilers:

```shell
sudo apt update && sudo apt install -y --no-install-recommends                         \
  ca-certificates curl gnupg jq software-properties-common                         &&  \
sudo bash external/infraCommons/tools/apt/addAptSources.sh -y                      &&  \
sudo apt update && sudo apt install -y --no-install-recommends                         \
  $(sh external/infraCommons/tools/extractDependencies.sh "Basics Compilers" systemDependencies.json)
```

The Python wheels build for `python3.14`; on Ubuntu 24.04 it comes from the deadsnakes PPA
(`addAptSources.sh -y deadsnakes`). The compilers install under versioned names only, so register
the unversioned ones:

```shell
sudo update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-15 100          \
  --slave /usr/bin/g++ g++ /usr/bin/g++-15                                       \
  --slave /usr/bin/gfortran gfortran /usr/bin/gfortran-15                    &&  \
sudo update-alternatives --install /usr/bin/clang clang /usr/bin/clang-22 100    \
  --slave /usr/bin/clang++ clang++ /usr/bin/clang++-22                           \
  --slave /usr/bin/flang flang /usr/bin/flang-22
```

> [!WARNING]
> Do not symlink `nvcc` into `/usr/bin`. `nvcc` locates its toolkit through the path it is invoked
> as, and CMake prefers an `nvcc` beside the C++ compiler over the ones on `PATH`, so such a
> symlink breaks CUDA detection. Hand CMake its path instead, as below.

### 🧑‍💻 Configure, install system packages, build

```shell
cmake --preset gnu-shared -S ${SOURCE_TREE} -B ${BUILD_TREE}   \
    -DCMAKE_CUDA_COMPILER=/usr/local/cuda/bin/nvcc             \
    -DCMAKE_CUDA_ARCHITECTURES=all-major                       \
    -DCMAKE_INSTALL_PREFIX=${INSTALL_TREE}

sudo apt install -y --no-install-recommends $(cat ${BUILD_TREE}/systemDependencies.txt)

cmake --build ${BUILD_TREE}
```

The build installs into `${INSTALL_TREE}` as it goes. `all-major` covers every major GPU
architecture; for one known machine use its compute capability without the dot (`120`) or
`native`. Every cache entry given to this configure is forwarded to each library's own configure.

## 🎛️ Customization

### Presets

[CMakePresets.json](CMakePresets.json) offers `gnu-shared` and `clang-shared`: Ninja, shared
libraries, `/opt/robotFarm`, and the system's unversioned compilers. Without a preset robotFarm
builds static archives. To pin a compiler version, pass a toolchain file from
[infraCommons](https://github.com/ajakhotia/infraCommons/tree/main/cmake/toolchains)
(`linux-gnu-15.cmake`, `linux-clang-22.cmake`, ...) as `-DCMAKE_TOOLCHAIN_FILE`.

### Choosing libraries

- `-DROBOT_FARM_REQUESTED_BUILD_LIST="Eigen3ExternalProject;OpenCVExternalProject"` builds those
  recipes and what they depend on.
- `-DROBOT_FARM_SKIP_<project>=ON` skips one, such as `ROBOT_FARM_SKIP_OpenCVContribExternalProject`
  for OpenCV without contrib and its CUDA modules.
- `-DROBOT_FARM_SKIP_Python3ExternalProject=OFF` builds Python 3 instead of using the system one.
- `-DOPENCV_ENABLE_NONFREE=ON` enables OpenCV's non-free algorithms; check their licences first.
- `-DROBOT_FARM_<NAME>_URL=<url>` (or `_GIT_TAG`) builds another version of a library.

A consumer project that builds a robotFarm subset in its own images lists the system packages it
needs itself: union the groups of `systemDependencies.json` named after each project in the
subset, dependencies included. The `systemDependencies.txt` a configure writes is that union.

## 🐍 Python wheels

Every library with a Python counterpart also lands as a wheel in
`${INSTALL_TREE}/share/robotFarm/wheels`, built against the libraries in the prefix:

| Wheels | Built from |
|---|---|
| `torch`, `torchvision`, `triton` | PyTorch and torchvision with CUDA, cuDNN and NCCL; Triton prebuilt, at the release PyTorch pins |
| `tensorrt`, `torch-tensorrt`, `onnxruntime`, `onnx` | TensorRT's binding, Torch-TensorRT's frontend, Microsoft's prebuilt `onnxruntime-gpu`, ONNX |
| `opencv-python`, `vtk`, `open3d`, `ogre-python` | OpenCV's `cv2`, VTK, Open3D (without its GUI), OGRE |
| `gz-math9`, `gz-msgs12`, `gz-transport15`, `gz-sim10`, `sdformat16` | the Gazebo bindings |
| `protobuf`, `flatbuffers`, `pycapnp`, `eclipse-zenoh` | the runtimes matching protoc, flatc, capnp and zenoh-c |

Each wheel carries the name PyPI packages depend on and the upstream version with the local label
`+robotfarm` (`2.15.0+robotfarm`); `opencv-python-headless` and the contrib names alias
`opencv-python`, and `onnxruntime-gpu` aliases `onnxruntime`. Installed with the directory's `constraints.txt`, any package that depends on one
of these, directly or through its own dependencies, gets robotFarm's build instead of a PyPI wheel
carrying a second copy of the library:

```shell
WHEELS=/opt/robotFarm/share/robotFarm/wheels
pip install --find-links ${WHEELS} --constraint ${WHEELS}/constraints.txt torch ultralytics open3d
```

or declare it as a uv flat index, which uv consults before PyPI:

```toml
[[tool.uv.index]]
name = "robotfarm"
url = "/opt/robotFarm/share/robotFarm/wheels"
format = "flat"
```

CI checks this with [tools/checkWheelConflicts.py](tools/checkWheelConflicts.py), which resolves
representative consumers and fails on any wheel bundling or exporting a library of the prefix.
The wheels link against the prefix and the NVIDIA apt packages rather than bundling them, so they
suit the machine or image they were built for, and one interpreter:
`-DROBOT_FARM_PYTHON_EXECUTABLE` (default `python3.14`), which every project's bindings build for.
