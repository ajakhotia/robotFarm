#[[ OpenAI's prebuilt Triton, the release PyTorch's .ci/docker/triton_version.txt pins and that
    torch.compile needs for GPUs. Building it means building its pinned LLVM; the wheel carries
    only the compiler and its own copies of ptxas and CUPTI, which it loads by path. ]]
set(TRITON_VERSION 3.9.0)
set(TRITON_WHEEL_x86_64
  "https://files.pythonhosted.org/packages/3f/c9/af85b25e0d98bd921a7646ad1db1c8746250ee04b8f1595982d29b6283cf/triton-${TRITON_VERSION}-cp312-abi3-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl"
  5e52ab4e2f1d64f0ac494c9aa723697b793f81a91c4cae4c36608ca0bc4267bf)
set(TRITON_WHEEL_aarch64
  "https://files.pythonhosted.org/packages/c2/7f/79490a3e16cbda1817f00ad6d05694020f1decb1e063f96e83d1cfd2558d/triton-${TRITON_VERSION}-cp312-abi3-manylinux_2_27_aarch64.manylinux_2_28_aarch64.whl"
  5542f4328472fd827dbb1ec43873364c2894682cc3f5d1c74a643762900e243e)
list(GET TRITON_WHEEL_${CMAKE_SYSTEM_PROCESSOR} 0 TRITON_WHEEL_URL)
list(GET TRITON_WHEEL_${CMAKE_SYSTEM_PROCESSOR} 1 TRITON_WHEEL_HASH)

robot_farm_add_project(TritonExternalProject
  SHARED_ONLY
  WHEEL
  URL ${TRITON_WHEEL_URL}
  URL_HASH SHA256=${TRITON_WHEEL_HASH}
  DOWNLOAD_NO_EXTRACT TRUE
  DOWNLOAD_DIR ${CMAKE_BINARY_DIR}/Triton/wheel
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${ROBOT_FARM_ADOPT}
    --name triton
    --version ${TRITON_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    ${CMAKE_BINARY_DIR}/Triton/wheel
  INSTALL_COMMAND "")
