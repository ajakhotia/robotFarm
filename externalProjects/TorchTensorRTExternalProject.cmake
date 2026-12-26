#[[ The Python (dynamo) frontend only; the TorchScript C++ runtime, the only user of the pinned
    pybind11, builds with Bazel against downloaded TensorRT and CUDA archives. RELEASE takes the
    version from BUILD_VERSION; the DLFW profile takes robotFarm's tensorrt wheel instead of
    PyPI's tensorrt-cu13 ones. ]]
# The release candidate, until 2.16.0 itself is out.
set(TORCHTENSORRT_VERSION 2.16.0rc1)
robot_farm_add_project(TorchTensorRTExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/pytorch/TensorRT/archive/refs/tags/v2.16.0-rc1.tar.gz"
  URL_HASH SHA256=54f95e397b0dff3a6e43b8034119eb616e13dc7433f497a5ec6a21faad802976
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      BUILD_VERSION=${TORCHTENSORRT_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      PYTHON_ONLY=1
      RELEASE=1
    ${ROBOT_FARM_UV_BUILD} --out-dir <BINARY_DIR>/dist <SOURCE_DIR>
      -C--build-option=--dlfw
  INSTALL_COMMAND ""
  DEPENDS
    PyTorchExternalProject
    TensorRTExternalProject)
