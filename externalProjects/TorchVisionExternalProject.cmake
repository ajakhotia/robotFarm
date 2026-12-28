#[[ libtorchvision, and a wheel whose Python code loads it. Upstream compiles the same sources again
    into the wheel; a program that loaded both copies would register every operator twice, which
    PyTorch refuses. The patch points the Python code at the installed library and adds what only the
    wheel's build had: the quantized operators and nvJPEG. ]]
set(TORCHVISION_VERSION 0.29.2)

robot_farm_add_project(TorchVisionExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/pytorch/vision/archive/refs/tags/v${TORCHVISION_VERSION}.tar.gz"
  URL_HASH SHA256=6239575329eb0149ff7a7f5cabfab254129f758961afdba650aab37276d8196d
  PATCH torchVision.patch
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${CMAKE_COMMAND} -E env
        BUILD_VERSION=${TORCHVISION_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      ${ROBOT_FARM_UV_BUILD} --out-dir <BINARY_DIR>/dist <SOURCE_DIR>
  DEPENDS
    PyTorchExternalProject
  CMAKE_ARGS
    # PyTorch's CMake package ignores CMAKE_CUDA_ARCHITECTURES and reads this instead.
    "-DTORCH_CUDA_ARCH_LIST:STRING=${ROBOT_FARM_TORCH_CUDA_ARCH_LIST}"
    -DWITH_CUDA:BOOL=ON
    -DWITH_WEBP:BOOL=ON)
