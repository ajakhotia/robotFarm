robot_farm_cuda_architectures(OUTPUT_VARIABLE ONNXRUNTIME_CUDA_ARCHITECTURES)
string(REPLACE ";" "${ROBOT_FARM_LIST_SEPARATOR}" ONNXRUNTIME_CUDA_ARCHITECTURES "${ONNXRUNTIME_CUDA_ARCHITECTURES}")

#[[ Skipped by default: github.com/microsoft/onnxruntime has answered 404, with no successor,
    since November 2026. The CUDA build names its wheel onnxruntime-gpu; it is renamed to the
    onnxruntime that dependents (boxmot) require. Dependencies the pin accepts come from the
    prefix; the rest are fetched. ]]
robot_farm_add_project(OnnxRuntimeExternalProject
  SHARED_ONLY
  SKIP_BY_DEFAULT
  WHEEL
  URL "https://github.com/microsoft/onnxruntime/archive/refs/tags/v1.32.0.tar.gz"
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${ROBOT_FARM_PYTHON} <SOURCE_DIR>/tools/ci_build/build.py
      --allow_running_as_root
      --build_dir <BINARY_DIR>
      --config Release
      --update
      --build
      --build_wheel
      --skip_submodule_sync
      --skip_tests
      --compile_no_warning_as_error
      --cmake_generator Ninja
      --use_cuda
      --cuda_home ${CMAKE_CUDA_COMPILER_TOOLKIT_ROOT}
      --cudnn_home /usr
      --use_tensorrt
      --tensorrt_home ${CMAKE_INSTALL_PREFIX}/lib/TensorRT-Enterprise
      --cmake_extra_defines
        CMAKE_C_COMPILER=${CMAKE_C_COMPILER}
        CMAKE_CXX_COMPILER=${CMAKE_CXX_COMPILER}
        CMAKE_CUDA_HOST_COMPILER=${CMAKE_CUDA_HOST_COMPILER}
        CMAKE_CUDA_ARCHITECTURES=${ONNXRUNTIME_CUDA_ARCHITECTURES}
        CMAKE_PREFIX_PATH=${CMAKE_INSTALL_PREFIX}
        CMAKE_INSTALL_RPATH_USE_LINK_PATH=ON
        onnxruntime_PREFER_SYSTEM_LIB=ON
    COMMAND ${CMAKE_COMMAND} -E copy_directory <BINARY_DIR>/Release/dist <BINARY_DIR>/dist
    COMMAND ${ROBOT_FARM_PYTHON} ${ROBOT_FARM_WHEELHOUSE_TOOL} rename
      --name onnxruntime
      --version 1.32.0+${ROBOT_FARM_WHEEL_LABEL}
      <BINARY_DIR>/dist
  INSTALL_COMMAND ""
  DEPENDS
    AbseilExternalProject
    Eigen3ExternalProject
    FlatBuffersExternalProject
    NlohmannJsonExternalProject
    ProtobufExternalProject
    TensorRTExternalProject)
