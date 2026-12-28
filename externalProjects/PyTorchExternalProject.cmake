#[[ pybind11 and fmt stay PyTorch's own: its C++ headers include them, so its wheel carries them.
    Both are the releases robotFarm builds, 3.1.0 and 12.2.1; move them together.

    The patch carries two upstream fixes that landed after 2.16.0: pytorch/pytorch#205615 adapts the
    sparse solver to cuDSS 1.0, and pytorch/pytorch#208290 restores an include that builds with
    cuDSS need. Drop each with the first release that has it.

    NVIDIA's apt packages keep cuSPARSELt in a directory per CUDA version, outside the paths PyTorch
    searches. ]]
set(PYTORCH_VERSION 2.16.0)

# Like PyPI's torch, the wheel requires the Triton its release pins.
include(${ROBOT_FARM_PROJECT_DIR}/TritonExternalProject.cmake)

robot_farm_add_project(PyTorchExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/pytorch/pytorch/releases/download/v${PYTORCH_VERSION}/torch-${PYTORCH_VERSION}.tar.gz"
  URL_HASH SHA256=b4f7db72157fab7017df38e7b447210c3899fc2a601319af0469631736e6d752
  PATCH pytorch.patch
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      PYTORCH_BUILD_VERSION=${PYTORCH_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      PYTORCH_BUILD_NUMBER=1
      PYTORCH_EXTRA_INSTALL_REQUIREMENTS=triton==${TRITON_VERSION}
      CMAKE_POLICY_VERSION_MINIMUM=${CMAKE_POLICY_VERSION_MINIMUM}
      "TORCH_CUDA_ARCH_LIST=${ROBOT_FARM_TORCH_CUDA_ARCH_LIST}"
    ${ROBOT_FARM_UV_BUILD} --out-dir <BINARY_DIR>/dist <SOURCE_DIR>
      -Ccmake.define.CMAKE_C_COMPILER=${CMAKE_C_COMPILER}
      -Ccmake.define.CMAKE_CXX_COMPILER=${CMAKE_CXX_COMPILER}
      -Ccmake.define.CMAKE_CUDA_HOST_COMPILER=${CMAKE_CUDA_HOST_COMPILER}
      -Ccmake.define.CMAKE_PREFIX_PATH=${CMAKE_INSTALL_PREFIX}
      -Ccmake.define.CMAKE_INSTALL_RPATH_USE_LINK_PATH=ON
      -Ccmake.define.BLAS=OpenBLAS
      -Ccmake.define.BUILD_CUSTOM_PROTOBUF=OFF
      -Ccmake.define.BUILD_TEST=OFF
      -Ccmake.define.USE_CUDA=ON
      -Ccmake.define.USE_CUDNN=ON
      -Ccmake.define.USE_CUDSS=ON
      -Ccmake.define.USE_CUSPARSELT=ON
      -Ccmake.define.CUSPARSELT_INCLUDE_DIR=/usr/include/libcusparseLt/13
      -Ccmake.define.CUSPARSELT_LIBRARY=/usr/lib/${CMAKE_SYSTEM_PROCESSOR}-linux-gnu/libcusparseLt/13
      -Ccmake.define.USE_SYSTEM_EIGEN_INSTALL=ON
      -Ccmake.define.USE_SYSTEM_NCCL=ON
  INSTALL_COMMAND ""
  DEPENDS
    CudssExternalProject
    Eigen3ExternalProject
    ProtobufExternalProject
    TritonExternalProject)
