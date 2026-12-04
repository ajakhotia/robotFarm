robot_farm_cuda_architectures(OUTPUT_VARIABLE TORCHVISION_CUDA_ARCH_LIST TORCH_STYLE)

# Builds against the torch in the build venv. FORCE_CUDA builds the CUDA kernels without a GPU.
robot_farm_add_project(TorchVisionExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/pytorch/vision/archive/refs/tags/v0.29.2.tar.gz"
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      BUILD_VERSION=0.29.2+${ROBOT_FARM_WHEEL_LABEL}
      CC=${CMAKE_C_COMPILER}
      CXX=${CMAKE_CXX_COMPILER}
      CUDAHOSTCXX=${CMAKE_CUDA_HOST_COMPILER}
      FORCE_CUDA=1
      "TORCH_CUDA_ARCH_LIST=${TORCHVISION_CUDA_ARCH_LIST}"
    ${ROBOT_FARM_PYTHON} -m build --wheel --no-isolation --outdir <BINARY_DIR>/dist <SOURCE_DIR>
  INSTALL_COMMAND ""
  DEPENDS
    PyTorchExternalProject)
