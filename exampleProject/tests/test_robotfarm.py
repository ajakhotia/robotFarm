"""Checks that robotFarm's libraries work together in one program.

Two libraries that each bring their own copy of a third one can crash or give wrong results when a
program uses both. robotFarm builds them all against one copy, and these tests confirm it.

A test is skipped when this project does not depend on its library. To run them all:

  uv run --group robotfarm pytest
"""

import importlib
import importlib.metadata
import subprocess
import sys
from pathlib import Path

import pytest


# The name to install, as in pyproject.toml, is often not the name to import.
@pytest.mark.parametrize(("package", "module"), [
    ("dartpy", "dartpy"),
    ("eclipse-zenoh", "zenoh"),
    ("flatbuffers", "flatbuffers"),
    ("gdal", "osgeo.gdal"),
    ("gz-math9", "gz.math"),
    ("gz-msgs12", "gz.msgs"),
    ("gz-sim10", "gz.sim"),
    ("gz-transport15", "gz.transport"),
    ("ogre-python", "Ogre"),
    ("onnx", "onnx"),
    ("onnxruntime-gpu", "onnxruntime"),
    ("open3d", "open3d"),
    ("opencv-python", "cv2"),
    ("pillow", "PIL.Image"),
    ("protobuf", "google.protobuf"),
    ("pycapnp", "capnp"),
    ("sdformat16", "sdformat"),
    ("tensorrt", "tensorrt"),
    ("torch", "torch"),
    ("torch-tensorrt", "torch_tensorrt"),
    ("torchvision", "torchvision"),
    ("triton", "triton"),
    ("vtk", "vtk"),
])
def test_library_is_robotfarms_and_imports(package, module):
    try:
        version = importlib.metadata.version(package)
    except importlib.metadata.PackageNotFoundError:
        pytest.skip(f"This project does not depend on {package}.")

    assert version.endswith("+robotfarm")
    importlib.import_module(module)


# The Python packages use the same C++ libraries that a C++ program finds with find_package. Each module
# starts in a fresh Python here, so that what one loads cannot hide what another lacks.
@pytest.mark.parametrize(("module", "library"), [
    ("cv2", "libprotobuf.so"),
    ("onnx", "libonnx.so"),
    ("onnx", "libonnx_proto.so"),
    ("onnx", "libprotobuf.so"),
    ("onnxruntime", "libonnx.so"),
    ("onnxruntime", "libonnxruntime.so"),
    ("onnxruntime", "libprotobuf.so"),
    ("torch", "libonnx.so"),
    ("torch", "libprotobuf.so"),
    ("torch", "libtorch_cpu.so"),
    ("torch", "libtorch_cuda.so"),
    ("torch_tensorrt", "libtorchtrt.so"),
    ("torchvision", "libtorchvision.so"),
])
def test_module_loads_robotfarms_library(module, library):
    # Linux lists in /proc/self/maps every file that a program has loaded.
    program = f"import {module}; print(open('/proc/self/maps').read())"
    output = subprocess.run([sys.executable, "-c", program], capture_output=True, check=True, text=True)

    loaded_files = [Path(line.split()[-1]) for line in output.stdout.splitlines() if "/" in line]
    library_directories = {file.parent for file in loaded_files if file.name.startswith(library)}

    assert library_directories == {Path("/opt/robotFarm/lib")}
