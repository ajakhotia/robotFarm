[![docker-image](https://github.com/ajakhotia/robotFarm/actions/workflows/docker-image.yaml/badge.svg)](https://github.com/ajakhotia/robotFarm/actions/workflows/docker-image.yaml)

# robotFarm

**Current robotics and AI libraries, built to work together, for C++ and Python.**

<p align="center">
  <a href="https://pytorch.org"><img src="docs/logos/pytorch.svg" width="150" alt="PyTorch"></a>
  <a href="https://onnx.ai"><img src="docs/logos/onnx.svg" width="150" alt="ONNX"></a>
  <a href="https://opencv.org"><img src="docs/logos/opencv.svg" width="150" alt="OpenCV"></a>
  <a href="https://www.open3d.org"><img src="docs/logos/open3d.svg" width="150" alt="Open3D"></a>
  <a href="https://vtk.org"><img src="docs/logos/vtk.svg" width="150" alt="VTK"></a>
  <a href="https://www.ogre3d.org"><img src="docs/logos/ogre.svg" width="150" alt="OGRE"></a>
  <a href="https://python-pillow.github.io"><img src="docs/logos/pillow.svg" width="150" alt="Pillow"></a>
  <a href="http://ceres-solver.org"><img src="docs/logos/ceres.svg" width="150" alt="Ceres Solver"></a>
  <a href="https://github.com/DrTimothyAldenDavis/SuiteSparse"><img src="docs/logos/suitesparse.svg" width="150" alt="SuiteSparse"></a>
  <a href="https://libeigen.gitlab.io"><img src="docs/logos/eigen.svg" width="150" alt="Eigen"></a>
  <a href="https://gazebosim.org"><img src="docs/logos/gazebo.svg" width="150" alt="Gazebo"></a>
  <a href="https://dartsim.github.io"><img src="docs/logos/dart.svg" width="150" alt="DART"></a>
  <a href="https://ardupilot.org"><img src="docs/logos/ardupilot.svg" width="150" alt="ArduPilot"></a>
  <a href="https://www.sfml-dev.org"><img src="docs/logos/sfml.svg" width="150" alt="SFML"></a>
  <a href="https://gdal.org"><img src="docs/logos/gdal.svg" width="150" alt="GDAL"></a>
  <a href="https://protobuf.dev"><img src="docs/logos/protobuf.svg" width="150" alt="Protocol Buffers"></a>
  <a href="https://capnproto.org"><img src="docs/logos/capnproto.svg" width="150" alt="Cap'n Proto"></a>
  <a href="https://zenoh.io"><img src="docs/logos/zenoh.svg" width="150" alt="Eclipse Zenoh"></a>
  <a href="https://www.boost.org"><img src="docs/logos/boost.svg" width="150" alt="Boost"></a>
  <a href="https://abseil.io"><img src="docs/logos/abseil.svg" width="150" alt="Abseil"></a>
</p>

<p align="center"><sub>Logos belong to their respective projects. Their use here does not imply endorsement.</sub></p>

A robot's software often needs OpenCV, PyTorch, Ceres and Gazebo in the same program. Two things get
in the way:

- **The operating system is behind.** Ubuntu 24.04 packages OpenCV 4.6 and Ubuntu 26.04 packages
  4.10. robotFarm builds 5.1.
- **Separately built libraries collide.** Each may bring its own Protobuf, Eigen or OpenCV. When two
  versions with different APIs or ABIs meet in one program, it may fail to compile, crash, or
  quietly compute wrong results.

robotFarm pins a recent version of each library and builds them against one another into a single
directory, `/opt/robotFarm`. CMake finds the C++ libraries there, and `uv` or `pip` installs the
matching Python wheels from there. You can take the result as a Docker image or build it yourself.

## What's inside

Find and use each library as its own documentation says: C++ projects call the same `find_package`,
and Python programs have the same `import`. For PyTorch, TorchVision, Torch-TensorRT and ONNX, the
wheels load the installed C++ libraries, so a program that uses both languages has one copy of each.

### Versions

The Python column is the name to install. A library without one is for C++ only.

| Library | Version | Python |
|---|---|---|
| **Machine learning** | | |
| PyTorch | 2.16.0 | `torch` |
| TorchVision | 0.29.2 | `torchvision` |
| Torch-TensorRT | 2.16.0-rc1, a release candidate | `torch-tensorrt` |
| Triton | 3.9.0 | `triton` |
| ONNX | 1.23.2 | `onnx` |
| ONNX Runtime | 1.32.0 | `onnxruntime-gpu` |
| NVIDIA TensorRT | 11.5.0 | `tensorrt` |
| NVIDIA cuDSS | 1.0.0 |  |
| **Vision and 3D** | | |
| OpenCV, with contrib and CUDA | 5.1.0 | `opencv-python` |
| Open3D | 0.20.0 | `open3d` |
| VTK | 9.6.2 | `vtk` |
| OGRE | 14.5.2 | `ogre-python` |
| OGRE-Next | commit `fce90a5c` |  |
| OpenSceneGraph | 3.6.5 |  |
| Assimp | 6.0.4 |  |
| Pillow | 13.0.0 | `pillow` |
| libavif | 1.4.2 |  |
| **Math and optimization** | | |
| Ceres Solver | commit `5858496d` |  |
| SuiteSparse | 7.13.0 |  |
| Eigen | 5.0.1 |  |
| **Simulation** | | |
| Gazebo Jetty: gz-sim | 10.5.0 | `gz-sim10` |
| Gazebo Jetty: gz-math | 9.2.0 | `gz-math9` |
| Gazebo Jetty: gz-msgs | 12.0.2 | `gz-msgs12` |
| Gazebo Jetty: gz-transport | 15.1.0 | `gz-transport15` |
| Gazebo Jetty: gz-cmake | 5.1.1 |  |
| Gazebo Jetty: gz-common | 7.3.1 |  |
| Gazebo Jetty: gz-fuel-tools | 11.0.0 |  |
| Gazebo Jetty: gz-gui | 10.0.0 |  |
| Gazebo Jetty: gz-launch | 9.0.1 |  |
| Gazebo Jetty: gz-physics | 9.4.0 |  |
| Gazebo Jetty: gz-plugin | 4.0.0 |  |
| Gazebo Jetty: gz-rendering | 10.0.2 |  |
| Gazebo Jetty: gz-sensors | 10.0.2 |  |
| Gazebo Jetty: gz-tools | 2.0.4 |  |
| Gazebo Jetty: gz-utils | 4.0.0 |  |
| SDFormat | 16.1.0 | `sdformat16` |
| DART | 6.20.6 | `dartpy` |
| FCL | commit `be0f1b9b` |  |
| ArduPilot Copter simulator | 4.7.3 |  |
| ArduPilot's Gazebo plugin | commit `f116b035` |  |
| **Messaging and data** | | |
| Protocol Buffers | 35.1, its Python package 7.35.1 | `protobuf` |
| FlatBuffers | 25.12.19 | `flatbuffers` |
| Cap'n Proto | 1.5.0, its Python package 2.2.4 | `pycapnp` |
| Eclipse Zenoh, for C, C++ and Python | 1.10.0 | `eclipse-zenoh` |
| msgpack-cxx | 9.0.0 |  |
| nlohmann/json | 3.12.0 |  |
| RapidJSON | commit `297637bc` |  |
| gSOAP | commit `e1f69058` |  |
| Oat++ | 1.3.1 |  |
| Oat++ WebSocket | 1.3.0 |  |
| **Geospatial** | | |
| GDAL | 3.13.4 | `gdal` |
| **Foundations** | | |
| Boost | 1.93.0 |  |
| Abseil | 20260817.0 |  |
| fmt | 12.2.1 |  |
| spdlog | 1.17.0 |  |
| glog | 0.7.1 |  |
| gflags | 2.3.1 |  |
| pybind11 | 3.1.0 | `pybind11` |
| GoogleTest | 1.18.0 |  |
| SFML | 2.6.2 |  |

TensorRT and cuDSS are included as NVIDIA's own binaries, because other libraries here need them.
Triton is OpenAI's own binary. A library with a commit instead of a version is pinned to it.

## Platforms

| | Supported |
|---|---|
| Operating system | Ubuntu 24.04 and Ubuntu 26.04 |
| Processor | x86-64. ARM64 is planned: the recipes allow for it, but no ARM64 image is built or tested yet. |
| GPU | NVIDIA with CUDA 13. The images are compiled for compute capability 7.5 and newer. |
| Python | 3.14 |

Everything in `/opt/robotFarm` works only on the Ubuntu release, processor type and Python version
it was built for.

## Licenses

robotFarm's own code is under the [MIT license](LICENSE). **That license does not cover the
libraries robotFarm downloads, builds or ships.** Each one keeps its own license. Some are copyleft,
such as ArduPilot (GPLv3), and some are proprietary, such as TensorRT and cuDSS.

**You are responsible for complying with the license of every component you use or redistribute**,
including when you pass on an image that contains `/opt/robotFarm`.

## Try it

Start a shell in the Ubuntu 26.04 image, a download of about 15 GB:

```bash
docker run --rm -it ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:latest
```

For Ubuntu 24.04, use `ubuntu-24-04` in the name. To use your GPU, install the
[NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)
and add `--gpus all` after `--rm`.

The examples in the next two sections run as written in that shell.

To start a project of your own, copy [exampleProject](exampleProject/README.md). It is a complete
C++ and Python repository that runs a neural network on the GPU with robotFarm's libraries.

## Use it from C++

Point `CMAKE_PREFIX_PATH` at `/opt/robotFarm` and call `find_package` as usual. The images already
set that variable.

`CMakeLists.txt`:

```cmake
cmake_minimum_required(VERSION 3.27)
project(turnPoint LANGUAGES CXX)

find_package(Eigen3 REQUIRED)
find_package(OpenCV REQUIRED COMPONENTS core)

add_executable(turnPoint main.cpp)
target_link_libraries(turnPoint PRIVATE Eigen3::Eigen opencv_core)
```

`main.cpp`:

```cpp
#include <Eigen/Geometry>
#include <iostream>
#include <numbers>
#include <opencv2/core.hpp>
#include <opencv2/core/eigen.hpp>

int main()
{
  const Eigen::AngleAxisd quarterTurn(std::numbers::pi / 2.0, Eigen::Vector3d::UnitZ());
  const Eigen::Vector3d point = quarterTurn * Eigen::Vector3d::UnitX();

  cv::Mat pointMatrix;
  cv::eigen2cv(point, pointMatrix);
  std::cout << "OpenCV " << CV_VERSION << ": " << pointMatrix.t() << std::endl;
}
```

Build and run it:

```bash
cmake -S . -B build -DCMAKE_PREFIX_PATH=/opt/robotFarm -DCMAKE_CXX_STANDARD=20 &&                  \
cmake --build build &&                                                                             \
./build/turnPoint
```

> [!NOTE]
> Ceres and SuiteSparse cannot both be found in one CMake project, because Ceres ships a
> `FindSuiteSparse` that clashes with SuiteSparse's own package
> ([ceres-solver#1116](https://github.com/ceres-solver/ceres-solver/issues/1116)). Ask for Ceres
> alone; it brings SuiteSparse with it.

## Use it from Python

robotFarm's wheels are in `/opt/robotFarm/share/robotFarm/wheels`. They carry the names used on
PyPI, so any package that asks for `torch` or `opencv-python` can be given robotFarm's build.

### With uv

Register that directory as an index in your `pyproject.toml`:

```toml
[project]
name = "app"
version = "0.1"
requires-python = "==3.14.*"
dependencies = ["opencv-python", "requests", "ultralytics"]

[[tool.uv.index]]
name = "robotfarm"
url = "/opt/robotFarm/share/robotFarm/wheels"
format = "flat"
```

Create the environment and install into it:

```bash
uv venv --python /usr/bin/python3.14 &&                                                            \
uv sync &&                                                                                         \
uv run python -c 'import cv2, torch; print(cv2.__version__, torch.__version__)'
```

Here `opencv-python`, and the `torch` and `torchvision` that `ultralytics` needs, come from
robotFarm. `ultralytics` and `requests` come from PyPI.

To do this for all your projects, put the same entry in `~/.config/uv/uv.toml`. In that file the
heading is `[[index]]`.

### Which version you get

uv looks in robotFarm's index first and stops at the first index that has the package:

| Situation | Result |
|---|---|
| robotFarm has the package | robotFarm's version is installed, even when PyPI has a newer one. |
| robotFarm does not have the package | It comes from PyPI as usual. |
| Something requires exactly robotFarm's version, such as `torch==2.16.0` | Accepted. robotFarm's `2.16.0+robotfarm.3.2.0` counts as `2.16.0`. |
| Something requires a version robotFarm does not have, such as `torch<2.16` | **uv stops with an error.** It does not fall back to PyPI. |

These rules hold for the packages you ask for and for everything those packages depend on. Stopping
is deliberate: a second build of the same library from PyPI is the collision robotFarm exists to
prevent.

When uv stops, you have three choices:

1. Choose a release of the package that made the request which accepts robotFarm's version.
2. If you know the stated limit is too strict, override it in `pyproject.toml`, then test your
   program:

   ```toml
   [tool.uv]
   override-dependencies = ["torch==2.16.0"]
   ```

3. Use a robotFarm release that has the version you need, or
   [build robotFarm with it](docs/compiling.md#choose-what-to-build).

### With pip

pip has no order of preference between indexes, so give it both the directory and the list of exact
versions:

```bash
python3.14 -m venv .venv &&                                                                        \
.venv/bin/pip install                                                                              \
  --find-links /opt/robotFarm/share/robotFarm/wheels                                               \
  --constraint /opt/robotFarm/share/robotFarm/wheels/constraints.txt                               \
  opencv-python requests ultralytics
```

Without `--constraint`, pip takes a newer version from PyPI whenever there is one. The same is true
of `uv pip install --find-links`.

## Put it in your own image

Start from robotFarm's image:

```dockerfile
FROM ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:<tag>
```

- `<tag>` -> A release such as `3.2.0`, `latest` for the newest build of `main`, or a full commit
  hash.

Or copy `/opt/robotFarm` into an image of your own. It must be the same Ubuntu release, have the
[apt sources robotFarm uses](docs/compiling.md#build-natively), and install the packages listed in
`/opt/robotFarm/systemDependencies.txt`:

```dockerfile
COPY --from=ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:<tag> /opt/robotFarm /opt/robotFarm
```

Keep the directory at `/opt/robotFarm`: the Python wheels load their libraries from that path.

| Image | Contents |
|---|---|
| `ghcr.io/ajakhotia/robotfarm/<os>/deploy` | Compilers, CUDA, Python 3.14, `uv` and `/opt/robotFarm` |
| `ghcr.io/ajakhotia/robotfarm/<os>/base` | The same without `/opt/robotFarm` |

- `<os>` -> `ubuntu-24-04` or `ubuntu-26-04`.

## Build it yourself

You can build everything or only the libraries you name, in Docker or directly on your machine, with
your own versions and compiler options. See [Compiling robotFarm](docs/compiling.md).

## How it works

robotFarm is a CMake project that builds other projects. Each file in
[externalProjects/](externalProjects) is a recipe for one library: where its source is, what it
depends on, and how to build it.

```mermaid
flowchart LR
    classDef step fill: #172554, stroke: #60a5fa, color: #eff6ff, stroke-width: 1.5px
    classDef result fill: #14532d, stroke: #4ade80, color: #f0fdf4, stroke-width: 1.5px

    Venv["Create a Python 3.14<br/>build environment"]:::step

    subgraph Recipe["For each library, dependencies first"]
        direction LR
        Download["Download<br/>and patch"]:::step --> Build["Configure<br/>and build"]:::step --> Install["Install"]:::step --> Publish["Publish wheel,<br/>if it has one"]:::step
    end

    Venv --> Recipe
    Recipe --> Cpp["/opt/robotFarm<br/>include, lib, bin"]:::result
    Recipe --> Wheels["/opt/robotFarm<br/>share/robotFarm/wheels"]:::result

    style Recipe fill: #0c192c, stroke: #38bdf8, color: #f0f9ff, stroke-width: 1.5px
```

1. A temporary Python environment is created first, so that every Python binding is built for the
   same Python.
2. Each library is downloaded, patched where needed, built and installed into `/opt/robotFarm`. The
   next one builds against what is already there.
3. A library with Python bindings also publishes a wheel. Its version ends in `+robotfarm` and the version of
   robotFarm, such as `2.16.0+robotfarm.3.2.0`. The wheel is installed into the temporary
   environment too, so that later wheels, such as torchvision, build against it.

A few libraries keep a private copy of a dependency when their build leaves no choice. Continuous
integration checks every image: each CMake package must be found, and installing common PyPI
packages beside robotFarm's wheels must not bring in a second copy of a library.

## Contributing

To add a library, change a version or test a change, see [CONTRIBUTING.md](CONTRIBUTING.md).
