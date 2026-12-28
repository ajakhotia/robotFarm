# Compiling robotFarm

Build robotFarm yourself to choose the libraries, their versions or the compiler options. Otherwise,
use the [published images](../README.md#try-it).

A full build compiles more than 60 projects, PyTorch and OpenCV with CUDA among them, and takes
hours. Allow about 4 GB of memory for each parallel compile job.

## Get the source

```bash
git clone https://github.com/ajakhotia/robotFarm.git &&                                            \
cd robotFarm &&                                                                                    \
git submodule update --init
```

Run every command below from this directory.

## Choose what to build

These options work for both ways of building. Pass them to `cmake` in a native build, or add them to
the `cmake` command in [docker/ubuntu.dockerfile](../docker/ubuntu.dockerfile) for a Docker build.

| Option | Effect |
|---|---|
| `-DROBOT_FARM_REQUESTED_BUILD_LIST="Eigen3ExternalProject;OpenCVExternalProject"` | Builds only these recipes and what they depend on. Names are the files in [externalProjects/](../externalProjects). |
| `-DROBOT_FARM_SKIP_<recipe>=ON` | Leaves out a recipe. Skipping `OpenCVContribExternalProject` builds OpenCV without contrib and CUDA. |
| `-DROBOT_FARM_<NAME>_URL=<url>` or `-DROBOT_FARM_<NAME>_GIT_TAG=<tag>` | Builds another version. robotFarm's patch for that library is then not applied. Not supported for ONNX, ONNX Runtime, PyTorch, TorchVision and Torch-TensorRT, whose recipes need their patches. |
| `-DROBOT_FARM_PYTHON_EXECUTABLE=<path>` | Builds the wheels for this Python. The default is `python3.14`. |
| `-DROBOT_FARM_SKIP_Python3ExternalProject=OFF` | Also builds Python itself from source. |
| `-DROBOT_FARM_ONNXRUNTIME_COMPILE_JOBS=<jobs>` | Compiles at most this many files of ONNX Runtime at once. They need more memory than those of other libraries, so a good value is your memory divided by 5 GB: 6 on a 32 GB machine. Without it, only `CMAKE_BUILD_PARALLEL_LEVEL` limits ONNX Runtime, as it does every other library. |
| `-DROBOT_FARM_DOWNLOAD_DIR=<directory>` | Keeps downloaded sources here for later builds. |
| `-DOPENCV_ENABLE_NONFREE=ON` | Enables OpenCV's patented algorithms. Check their licenses first. |
| `-DBUILD_SHARED_LIBS=OFF` | Builds static libraries. Libraries that only work as shared ones, such as Gazebo and PyTorch, are left out. |

Any other `-D` option is passed on to every library.

## Build with Docker

You need Docker with Buildx, and a builder that can read robotFarm's published layer caches:

```bash
docker buildx create --name robotfarm --driver docker-container --bootstrap
```

Build the Ubuntu 26.04 image and load it into Docker:

```bash
bash scripts/normalize_repo_permissions.sh &&                                                      \
PLATFORMS=linux/amd64 docker buildx bake --builder robotfarm --load ubuntu-26-04-deploy
```

The first command gives the files the same permissions as in continuous integration, so that
unchanged layers are downloaded and not rebuilt. The image is named
`ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:local`.

For Ubuntu 24.04, build `ubuntu-24-04-deploy`. To build only the compilers and OS packages, replace
`deploy` with `base`.

## Build natively

These steps install compilers and packages on your Ubuntu 24.04 or 26.04 machine.

### 1. Add the package sources

Add the apt sources for GCC, Clang, CUDA and CMake, and on Ubuntu 24.04 the one for Python 3.14:

```bash
sudo apt-get update &&                                                                             \
sudo apt-get install -y --no-install-recommends                                                    \
  ca-certificates curl gnupg jq software-properties-common &&                                      \
sudo bash external/infraCommons/tools/apt/addAptSources.sh -y &&                                   \
if [[ "$(. /etc/os-release && echo "${VERSION_ID}")" == 24.04 ]]; then                             \
  sudo bash external/infraCommons/tools/apt/addAptSources.sh -y deadsnakes;                        \
fi
```

### 2. Install the compilers and tools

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

### 3. Make GCC 15 and Clang 22 the defaults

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
> **NEVER** link `nvcc` into `/usr/bin`. It finds the rest of CUDA relative to the path it is
> started from, so a link there breaks CMake's CUDA support. Put `/usr/local/cuda/bin` on `PATH`, or
> pass `-DCMAKE_CUDA_COMPILER=/usr/local/cuda/bin/nvcc`.

### 4. Configure

```bash
PATH="/usr/local/cuda/bin:${PATH}" cmake --preset gnu-shared                                       \
  -S .                                                                                             \
  -B <build_dir>                                                                                   \
  -DCMAKE_CUDA_ARCHITECTURES="<cuda_architectures>"                                                \
  -DROBOT_FARM_ONNXRUNTIME_COMPILE_JOBS=<onnxruntime_jobs>                                         \
  -DCMAKE_INSTALL_PREFIX="<install_prefix>"
```

- `<build_dir>` -> An empty directory to build in, such as `/tmp/robotFarm-build`.
- `<cuda_architectures>` -> Your GPU's compute capability without the dot, such as `89`, or
  `all-major` for every GPU generation. A Jetson AGX Orin is `87`, a Jetson AGX Thor `110`.
- `<onnxruntime_jobs>` -> Your memory divided by 5 GB, such as `6` on a 32 GB machine.
- `<install_prefix>` -> Where to install, such as `"${HOME}/opt/robotFarm"`. Use this path wherever
  the README says `/opt/robotFarm`.

The preset `clang-shared` builds with Clang instead.

### 5. Install the packages the chosen libraries need

Configuring writes their names to a file:

```bash
sudo apt-get update &&                                                                             \
sudo apt-get install -y --no-install-recommends $(cat <build_dir>/systemDependencies.txt)
```

### 6. Build and install

This runs one compile job for each 4 GB of memory, up to the number of processor cores. ONNX
Runtime keeps to the lower number from step 4, because its files need more memory:

```bash
memoryJobs=$(awk '/MemTotal/ {printf "%.0f", $2 / (4 * 1024 * 1024)}' /proc/meminfo) &&             \
cores=$(nproc) &&                                                                                   \
jobs=$(( memoryJobs < cores ? memoryJobs : cores )) &&                                              \
jobs=$(( jobs > 0 ? jobs : 1 )) &&                                                                  \
PATH="/usr/local/cuda/bin:${PATH}"                                                                  \
  CMAKE_BUILD_PARALLEL_LEVEL="${jobs}" CARGO_BUILD_JOBS="${jobs}" JOBS="${jobs}" MAX_JOBS="${jobs}" \
  cmake --build <build_dir> --parallel 1
```
