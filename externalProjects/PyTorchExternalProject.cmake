#[[ PyTorch's own protobuf: the system one puts the prefix includes ahead of its vendored
    headers. cuDSS is off: PyTorch targets the 0.x API, robotFarm ships 1.0 (Ceres needs it). ]]
set(PYTORCH_VERSION 2.15.0)

# Like PyPI's torch, the wheel requires the Triton its release pins.
include(${ROBOT_FARM_PROJECT_DIR}/TritonExternalProject.cmake)

robot_farm_add_project(PyTorchExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/pytorch/pytorch/releases/download/v${PYTORCH_VERSION}/torch-${PYTORCH_VERSION}.tar.gz"
  URL_HASH SHA256=be28591a7cf18387ee1b8668ceb4ca799c5601710ce20d519fb2ca851d312a6d
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      PYTORCH_BUILD_VERSION=${PYTORCH_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      PYTORCH_BUILD_NUMBER=1
      PYTORCH_EXTRA_INSTALL_REQUIREMENTS=triton==${TRITON_VERSION}
      CMAKE_POLICY_VERSION_MINIMUM=${CMAKE_POLICY_VERSION_MINIMUM}
      "TORCH_CUDA_ARCH_LIST=${ROBOT_FARM_TORCH_CUDA_ARCH_LIST}"
    ${ROBOT_FARM_PYTHON} -m build --wheel --no-isolation --outdir <BINARY_DIR>/dist <SOURCE_DIR>
      -Ccmake.define.CMAKE_C_COMPILER=${CMAKE_C_COMPILER}
      -Ccmake.define.CMAKE_CXX_COMPILER=${CMAKE_CXX_COMPILER}
      -Ccmake.define.CMAKE_CUDA_HOST_COMPILER=${CMAKE_CUDA_HOST_COMPILER}
      -Ccmake.define.CMAKE_PREFIX_PATH=${CMAKE_INSTALL_PREFIX}
      -Ccmake.define.CMAKE_INSTALL_RPATH_USE_LINK_PATH=ON
      -Ccmake.define.BLAS=OpenBLAS
      -Ccmake.define.BUILD_TEST=OFF
      -Ccmake.define.USE_CUDA=ON
      -Ccmake.define.USE_CUDNN=ON
      -Ccmake.define.USE_CUDSS=OFF
      -Ccmake.define.USE_SYSTEM_EIGEN_INSTALL=ON
      -Ccmake.define.USE_SYSTEM_NCCL=ON
  INSTALL_COMMAND ""
  DEPENDS
    Eigen3ExternalProject
    TritonExternalProject)
