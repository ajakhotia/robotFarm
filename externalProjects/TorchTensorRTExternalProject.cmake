#[[ The Python (dynamo) frontend only; the TorchScript C++ runtime, the only user of the pinned
    pybind11, builds with Bazel against downloaded TensorRT and CUDA archives. RELEASE takes the
    version from BUILD_VERSION; the DLFW profile takes robotFarm's tensorrt wheel instead of
    PyPI's tensorrt-cu13 ones. ]]
set(TORCHTENSORRT_VERSION 2.15.0)
robot_farm_add_project(TorchTensorRTExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/pytorch/TensorRT/archive/refs/tags/v${TORCHTENSORRT_VERSION}.tar.gz"
  URL_HASH SHA256=0d11b31e24c0d1d0251676af9f43b45e3889ff87a9b85e945e5841365d121c0f
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      BUILD_VERSION=${TORCHTENSORRT_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      PYTHON_ONLY=1
      RELEASE=1
    ${ROBOT_FARM_PYTHON} -m build --wheel --no-isolation --skip-dependency-check --outdir <BINARY_DIR>/dist <SOURCE_DIR>
      -C--build-option=--dlfw
  INSTALL_COMMAND ""
  DEPENDS
    PyTorchExternalProject
    TensorRTExternalProject)
