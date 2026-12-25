set(TORCHVISION_VERSION 0.29.2)

# Builds against the torch in the build venv. FORCE_CUDA builds the CUDA kernels without a GPU.
robot_farm_add_project(TorchVisionExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/pytorch/vision/archive/refs/tags/v${TORCHVISION_VERSION}.tar.gz"
  URL_HASH SHA256=6239575329eb0149ff7a7f5cabfab254129f758961afdba650aab37276d8196d
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      BUILD_VERSION=${TORCHVISION_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      CC=${CMAKE_C_COMPILER}
      CXX=${CMAKE_CXX_COMPILER}
      CUDAHOSTCXX=${CMAKE_CUDA_HOST_COMPILER}
      FORCE_CUDA=1
      "TORCH_CUDA_ARCH_LIST=${ROBOT_FARM_TORCH_CUDA_ARCH_LIST}"
    ${ROBOT_FARM_PYTHON} -m build --wheel --no-isolation --outdir <BINARY_DIR>/dist <SOURCE_DIR>
  INSTALL_COMMAND ""
  DEPENDS
    PyTorchExternalProject)
