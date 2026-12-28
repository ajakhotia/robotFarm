# exampleProject

Start here if you want to begin a project that uses robotFarm. This directory is a small, complete
project that you can run, read, and then copy to make your own.

**Your repository should look like this directory.** It should not look like robotFarm, the
repository this directory sits in. robotFarm builds the libraries and installs them in
`/opt/robotFarm`; your project only uses them.

The example runs a small neural network on the GPU, from C++ and from Python. You do not need to
understand neural networks to follow it.

Work through the steps in order:

1. [Start the container](#1-start-the-container)
2. [Build and run the C++ code](#2-build-and-run-the-c-code)
3. [Run the Python code](#3-run-the-python-code)
4. [Use C++ and Python together](#4-use-c-and-python-together)
5. [Read the files](#5-read-the-files)
6. [Make it your own](#6-make-it-your-own)

## 1. Start the container

A container is a ready-made Linux system that runs on your computer. robotFarm's container already
has the compilers and all the libraries, so there is nothing else to set up.

You need a Linux computer with an NVIDIA GPU, and these three things installed on it:

- [NVIDIA's GPU driver](https://www.nvidia.com/drivers)
- [Docker](https://docs.docker.com/engine/install)
- the [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html),
  which lets containers use the GPU

Get the code:

```bash
git clone https://github.com/ajakhotia/robotFarm.git
```

Go to this directory:

```bash
cd robotFarm/exampleProject
```

Start the container. The first start downloads about 15 GB:

```bash
docker run --rm -it --gpus all                                                                     \
  --user "$(id -u):$(id -g)" --env HOME=/tmp                                                       \
  --volume "${PWD}:/home/exampleProject" --workdir /home/exampleProject                            \
  ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:latest
```

You are now in a shell inside the container. It may greet you with `I have no name!`, which is
harmless. This directory appears there as `/home/exampleProject`: edit the files on your computer
with any editor, and the container sees the changes.

Check that the container can use your GPU. This prints a table with its name:

```bash
nvidia-smi
```

Type all the commands in steps 2 to 4 in this shell. To leave it, type `exit`.

## 2. Build and run the C++ code

If your project will use only Python, skip to step 3.

Prepare the build:

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=/opt/robotFarm
```

- `CMAKE_BUILD_TYPE=Release` asks for fast code. Use `Debug` when you want to step through it with a
  debugger.
- `CMAKE_PREFIX_PATH` tells CMake where robotFarm's libraries are.

Compile. Repeat this command whenever you change a C++ file:

```bash
cmake --build build
```

Run the tests, which check that the C++ code does what it promises:

```bash
ctest --test-dir build
```

Run the network on the GPU:

```bash
./build/bin/runInference --model resources/smallNetwork.onnx --provider cuda
```

It runs the network on the GPU and on the CPU, and compares the two results:

```
C++ with cuda matches the CPU.
```

Run it again with TensorRT, NVIDIA's library for running networks faster:

```bash
./build/bin/runInference --model resources/smallNetwork.onnx --provider tensorrt
```

Every program here explains its options when you add `--help`.

## 3. Run the Python code

`uv` manages the Python side. `uv run` creates the project's Python environment, installs the
libraries and starts the program. The first run takes longer; later runs repeat only what has
changed.

Run the network with PyTorch:

```bash
uv run -m example_project.inference.pytorch
```

It ends with:

```
PyTorch on the GPU matches the CPU.
torch.compile on the GPU matches the CPU.
```

That is all you need to run Python code. The programs below show the other ways to run the same
network, and each one also ends by saying that it matches the CPU.

Run it with TensorRT, from within PyTorch:

```bash
uv run -m example_project.inference.torch_tensorrt
```

Save the network to a file in the ONNX format, which programs without PyTorch can read:

```bash
uv run -m example_project.models.export_onnx --output resources/smallNetwork.onnx
```

Run that file with ONNX Runtime:

```bash
uv run -m example_project.inference.onnx_runtime --model resources/smallNetwork.onnx
```

Run the Python tests. They check the programs above, and that robotFarm's libraries work together in
one program:

```bash
uv run pytest
```

Some are skipped, because this project uses only a few of robotFarm's libraries. This command
installs the rest as well and tests all of them:

```bash
uv run --group robotfarm pytest
```

## 4. Use C++ and Python together

CMake builds the C++ code, and Python uses the result. When you ran `cmake --build build` in step 2,
CMake also made the `build` directory a Python environment that holds this project. All the programs
are in one place, `build/bin`: Python, your Python commands and your C++ programs.

Python can use C++ in two ways. The first is to start a C++ program. `compare-providers` is a Python
program that runs `runInference` twice, once with CUDA and once with TensorRT:

```bash
./build/bin/compare-providers --model resources/smallNetwork.onnx
```

The second is to call C++ functions directly. CMake built the Python module `example_project_engine`
for that, and this program imports it:

```bash
./build/bin/python -m example_project.inference.cpp_engine --model resources/smallNetwork.onnx
```

Programs that use C++ need `build/bin/python`, not `uv run`: the environment that `uv run` makes holds
only the Python part of the project.

While you develop, work from `build`. After you edit a Python file, just run the program again.
After you edit a C++ file, run `cmake --build build` first.

When the project is finished, install it. This makes a clean copy in the `install` directory, with
only what is needed to run it:

```bash
cmake --install build --prefix install
```

The same program now runs from there. It uses the C++ program and the network that were installed with
it, and no longer needs this repository:

```bash
./install/bin/compare-providers --model install/share/exampleProject/resources/smallNetwork.onnx
```

The C++ library is installed too. Another CMake project can use it with
`find_package(exampleProject)` and link to `exampleProject::engine`.

To install somewhere else, change the directory after `--prefix`. Always choose one: without it, CMake
would use the system's own `/usr/local`, and this project refuses that. Do not move it afterwards: a
Python environment works only where it was created.

You have now seen three Python environments:

| Environment | Made by | Use it to |
|---|---|---|
| `.venv` | `uv run` | run Python programs that use no C++ of yours |
| `build` | `cmake --build build` | work on C++, or on Python that uses it |
| `install` | `cmake --install build --prefix install` | run the finished project |

## 5. Read the files

```
exampleProject/                     the root of your repository
├── pyproject.toml                  describes the Python project and the libraries it needs
├── CMakeLists.txt                  describes the C++ build
├── cmake/                          lets other CMake projects find this one
├── resources/                      files that the programs read
│   └── smallNetwork.onnx           the network, saved by export_onnx.py
├── tests/                          the Python tests
└── src/example_project/            all the code, C++ and Python side by side
    ├── models/                     defines the network
    ├── inference/                  the Python programs that run it
    ├── engine/                     the C++ library, its program and its tests
    └── bindings/                   makes the C++ library a Python module
```

Read them in this order:

1. `src/example_project/models/small_network.py` defines the network.
2. `src/example_project/inference/pytorch.py` runs it. The other programs in `inference/` do the
   same with other libraries.
3. `tests/test_inference.py` tests those programs, and `tests/test_robotfarm.py` tests robotFarm's
   libraries.
4. `pyproject.toml` lists the libraries and explains how to choose their versions.
5. `CMakeLists.txt`, and the ones in `engine/` and `bindings/`, describe the C++ build.
   `src/example_project/inference/compare_providers.py` shows how Python finds a C++ program.
6. `src/example_project/engine/` holds the C++ code. Read its files in this order:
   - `include/example_project/engine/inferenceEngine.hpp` declares the class that runs a network.
   - `src/inferenceEngine.cpp` is the code of that class.
   - `src/runInference.cpp` is the C++ program from step 2.
   - `test/inferenceEngineTest.cpp` tests the class.
7. `src/example_project/bindings/engineBindings.cpp` makes the class available to Python.

## 6. Make it your own

These steps call the new project `my-robot`; use your own name instead. Run them on your computer,
not in the container.

Copy the files into a new directory beside robotFarm, leaving out what the earlier steps generated:

```bash
rsync -a --exclude .venv --exclude build --exclude install --exclude uv.lock --exclude __pycache__ ./ ../../my-robot
```

Go there:

```bash
cd ../../my-robot
```

Rename the directory that holds the code:

```bash
mv src/example_project src/my_robot
```

Rename the directory that holds the C++ headers:

```bash
mv src/my_robot/engine/include/example_project src/my_robot/engine/include/my_robot
```

Rename the file that lets other CMake projects find yours:

```bash
mv cmake/exampleProjectConfig.cmake.in cmake/myRobotConfig.cmake.in
```

Rename the project inside the files. The name has three spellings, for Python code, for
`pyproject.toml` and for CMake:

```bash
grep -rIlE 'example_project|example-project|exampleProject' .                                       \
  | xargs sed -i 's/example_project/my_robot/g; s/example-project/my-robot/g; s/exampleProject/myRobot/g'
```

Make it a Git repository:

```bash
git init
```

Start the container as in step 1, now from this directory:

```bash
docker run --rm -it --gpus all                                                                     \
  --user "$(id -u):$(id -g)" --env HOME=/tmp                                                       \
  --volume "${PWD}:/home/myRobot" --workdir /home/myRobot                                          \
  ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:latest
```

Check that your project works under its new name:

```bash
uv run -m my_robot.inference.pytorch
```

From here on, replace the example's code with yours:

| To | Do this |
|---|---|
| add a Python program | Create `src/my_robot/<package>/<program>.py` and an empty `__init__.py` beside it. Run it with `uv run -m my_robot.<package>.<program>`. |
| give a Python program its own command | Add it under `[project.scripts]` in `pyproject.toml`. |
| use another Python library | Add it to `dependencies` in `pyproject.toml`. |
| add a Python test | Add a function whose name starts with `test_` to a file in `tests/`. |
| add a C++ test | Add a `TEST` to a file in `src/my_robot/engine/test/`. |
| use another C++ library | Add `find_package` and `target_link_libraries` to `src/my_robot/engine/CMakeLists.txt`. |
| write only Python | Delete `CMakeLists.txt`, `cmake/`, and in `src/my_robot/` the directories `engine/` and `bindings/` and the programs `inference/cpp_engine.py` and `inference/compare_providers.py`. In `pyproject.toml`, delete `[project.scripts]` and `[tool.uv.build-backend]`. |
| write only C++ | Delete `pyproject.toml` and `tests/`, and in `src/my_robot/` everything except `engine/`. In `CMakeLists.txt`, delete the section about Python virtual environments and the line with `bindings`. |

## If something goes wrong

| What you see | What to do |
|---|---|
| `could not select device driver "" with capabilities: [[gpu]]` | Install the NVIDIA Container Toolkit from step 1, then restart Docker. |
| `No solution found when resolving dependencies` | `pyproject.toml` asks for a version robotFarm does not have. The message names the one that is available; its comments explain the rest. |
| `Could not find a package configuration file provided by ...` | Pass `-DCMAKE_PREFIX_PATH=/opt/robotFarm`, as in step 2. |
| `No module named 'example_project_engine'` | The program uses C++. Build with CMake, then start it with `./build/bin/python`, as in step 4. |
| `Choose a directory for the installation` | Add `--prefix install` to the install command, as in step 4. |
| ONNX Runtime refuses to load your own network on the GPU | Part of the network has no GPU version. The example forbids the slow CPU fallback on purpose; remove `disable_cpu_ep_fallback` to allow it. |
| TensorRT says that `IAttention` needs a newer GPU | Keep `decompose_attention=True`, as in `torch_tensorrt.py`. |
