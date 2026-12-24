#[[ Microsoft's prebuilt CUDA wheel: github.com/microsoft/onnxruntime has answered 404 since
    November 2026, so there is no source to build. It is republished as the onnxruntime that
    dependents (boxmot) require, and onnxruntime-gpu aliases it. Its TensorRT provider links TensorRT 10 and stays unavailable
    beside robotFarm's TensorRT 11; the CUDA provider uses the apt cuDNN and CUDA 13. ]]
set(ONNXRUNTIME_VERSION 1.32.0)
set(ONNXRUNTIME_WHEEL_VERSION ${ONNXRUNTIME_VERSION}+${ROBOT_FARM_WHEEL_LABEL})
set(ONNXRUNTIME_WHEEL_x86_64
  "https://files.pythonhosted.org/packages/3f/dd/96aa2326c63667e65282733ce6fa1206389f9f62a62d19187ffb4523b311/onnxruntime_gpu-${ONNXRUNTIME_VERSION}-cp314-cp314-manylinux_2_28_x86_64.whl"
  98a4ec16dd3c39cff09f1fcbc11fe7cd8074d9953ee6ca3827d5c2847c2a92db)
set(ONNXRUNTIME_WHEEL_aarch64
  "https://files.pythonhosted.org/packages/c9/45/91f27e255116938a0b3d53a8987f3758897a4d6dd8780f8cc9adee18e58c/onnxruntime_gpu-${ONNXRUNTIME_VERSION}-cp314-cp314-manylinux_2_34_aarch64.whl"
  0f1cf2ec565062f8b9713f0ef4ff5516cc32fc719c48d7fa7819235bf4996cd5)
list(GET ONNXRUNTIME_WHEEL_${CMAKE_SYSTEM_PROCESSOR} 0 ONNXRUNTIME_WHEEL_URL)
list(GET ONNXRUNTIME_WHEEL_${CMAKE_SYSTEM_PROCESSOR} 1 ONNXRUNTIME_WHEEL_HASH)

robot_farm_add_project(OnnxRuntimeExternalProject
  SHARED_ONLY
  WHEEL
  URL ${ONNXRUNTIME_WHEEL_URL}
  URL_HASH SHA256=${ONNXRUNTIME_WHEEL_HASH}
  DOWNLOAD_NO_EXTRACT TRUE
  DOWNLOAD_DIR ${CMAKE_BINARY_DIR}/OnnxRuntime/wheel
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${ROBOT_FARM_ADOPT}
    --name onnxruntime
    --upstream-name onnxruntime-gpu
    --version ${ONNXRUNTIME_WHEEL_VERSION}
    ${CMAKE_BINARY_DIR}/OnnxRuntime/wheel
  COMMAND ${ROBOT_FARM_PACK}
    --name onnxruntime-gpu
    --version ${ONNXRUNTIME_WHEEL_VERSION}
    --requires onnxruntime==${ONNXRUNTIME_WHEEL_VERSION}
    --pure
  INSTALL_COMMAND "")
