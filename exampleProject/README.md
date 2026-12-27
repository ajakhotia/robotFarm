# exampleProject

This directory shows what your own repository would look like when it uses robotFarm. Picture it as
the root of a repository called `exampleProject`, and make yours look like this one.

Do not model your repository on robotFarm itself, the directory above. robotFarm builds the
libraries and installs them in `/opt/robotFarm`. A project like this one only uses them.

The project runs a small neural network on the GPU, from C++ and from Python.

```
exampleProject/                     your repository
├── CMakeLists.txt                  builds the C++ code
├── pyproject.toml                  describes the Python project and what it needs
├── assets/
│   └── smallNetwork.onnx           the network, exported from Python
└── src/example_project/
    ├── engine/                     C++ library, a C++ program, and Python bindings
    ├── models/                     Python: the network, and its export to ONNX
    └── inference/                  Python: one program for each way to run the network
```

## Start the container

You need an NVIDIA GPU and the
[NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html).
From this directory, run:

```bash
docker run --rm -it --gpus all                                                                     \
  --user "$(id -u):$(id -g)" --env HOME=/tmp                                                       \
  --volume "${PWD}:/home/exampleProject" --workdir /home/exampleProject                            \
  ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:latest
```

Run all the commands below in that shell. The C++ and the Python workflow do not depend on each
other.

## C++ workflow

Configure the build. `CMAKE_PREFIX_PATH` tells CMake where robotFarm's libraries are:

```bash
cmake -S . -B build -G Ninja -DCMAKE_PREFIX_PATH=/opt/robotFarm
```

Compile:

```bash
cmake --build build
```

Run the network with ONNX Runtime's CUDA provider:

```bash
./build/bin/runInference assets/smallNetwork.onnx cuda
```

Run it with the TensorRT provider:

```bash
./build/bin/runInference assets/smallNetwork.onnx tensorrt
```

## Python workflow

`uv run` does everything in one step: it creates the environment, installs what `pyproject.toml`
lists, compiles the C++ engine, and runs the program. It repeats only what your changes require.

Run the network with PyTorch:

```bash
uv run -m example_project.inference.pytorch
```

Run it with Torch-TensorRT:

```bash
uv run -m example_project.inference.torch_tensorrt
```

Export it to ONNX, the format that ONNX Runtime and the C++ engine read:

```bash
uv run -m example_project.models.export_onnx assets/smallNetwork.onnx
```

Run the exported network with ONNX Runtime:

```bash
uv run -m example_project.inference.onnx_runtime assets/smallNetwork.onnx
```

Run it with this project's own C++ engine, called from Python:

```bash
uv run -m example_project.inference.cpp_engine assets/smallNetwork.onnx
```

Every program compares the GPU's result with the CPU's, and fails if they differ.

## Start your own project

1. Copy this directory into a new repository.
2. Rename `exampleProject` and `example_project` to your project's name, including the
   `example-project` entries in `pyproject.toml`.
3. List the robotFarm libraries you use: in `find_package` calls for C++, and under `dependencies`
   in `pyproject.toml` for Python.

These settings are easy to miss:

| Setting | Where | Without it |
|---|---|---|
| `[[tool.uv.index]]` | `pyproject.toml` | Python packages come from PyPI instead of robotFarm. |
| `extra-build-variables` | `pyproject.toml` | uv cannot find robotFarm's C++ libraries when it compiles, unless the environment sets `CMAKE_PREFIX_PATH`. |
| `cache-keys` | `pyproject.toml` | uv keeps using the old C++ build after you edit a C++ file. |
| `disable_cpu_ep_fallback` | your code | ONNX Runtime runs what the GPU cannot on the CPU, without an error. |
| `decompose_attention` | your code | Torch-TensorRT fails on networks with attention on GPUs older than CUDA capability 8.0. |

Leave `uv.lock` out of version control: it records the checksum of each robotFarm wheel, which
changes when robotFarm is rebuilt.
