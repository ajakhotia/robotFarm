#[[ The C++ runtime, and a wheel whose Python code loads it. PYTHON_ONLY leaves the C++ part out of
    the wheel's own build, which would compile it with Bazel against downloaded archives; upstream's
    CMake build uses robotFarm's libraries. The patch points the Python code at the installed
    library. RELEASE takes the version from BUILD_VERSION; the DLFW profile takes robotFarm's tensorrt
    wheel instead of PyPI's tensorrt-cu13 ones. ]]
# The release candidate, until 2.16.0 itself is out.
set(TORCHTENSORRT_VERSION 2.16.0rc1)
robot_farm_add_project(TorchTensorRTExternalProject
  SHARED_ONLY
  HEAVY
  WHEEL
  URL "https://github.com/pytorch/TensorRT/archive/refs/tags/v2.16.0-rc1.tar.gz"
  URL_HASH SHA256=54f95e397b0dff3a6e43b8034119eb616e13dc7433f497a5ec6a21faad802976
  PATCH torchTensorRT.patch
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    # The project sets its own RPATH, which leaves out TensorRT's directory.
    COMMAND ${ROBOT_FARM_PYTHON_VENV}/bin/patchelf --set-rpath $ORIGIN:$ORIGIN/TensorRT-Enterprise/lib
      ${CMAKE_INSTALL_PREFIX}/lib/libtorchtrt.so
      ${CMAKE_INSTALL_PREFIX}/lib/libtorchtrt_plugins.so
      ${CMAKE_INSTALL_PREFIX}/lib/libtorchtrt_runtime.so
    COMMAND ${CMAKE_COMMAND} -E env
        BUILD_VERSION=${TORCHTENSORRT_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
        PYTHON_ONLY=1
        RELEASE=1
      ${ROBOT_FARM_UV_BUILD} --out-dir <BINARY_DIR>/dist <SOURCE_DIR>
        -C--build-option=--dlfw
  DEPENDS
    PyTorchExternalProject
    TensorRTExternalProject
  CMAKE_ARGS
    # PyTorch's CMake package ignores CMAKE_CUDA_ARCHITECTURES and reads this instead.
    "-DTORCH_CUDA_ARCH_LIST:STRING=${ROBOT_FARM_TORCH_CUDA_ARCH_LIST}"
    -DTensorRT_ROOT:PATH=${CMAKE_INSTALL_PREFIX}/lib/TensorRT-Enterprise
    -DTORCHTRT_WARNINGS_AS_ERRORS:BOOL=OFF)
