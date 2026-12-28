#[[ The C++ library and, from the same build, the Python wheel, with the CUDA and TensorRT
    providers.

    FETCHCONTENT_TRY_FIND_PACKAGE_MODE makes it use robotFarm's libraries, protobuf and Abseil among
    them, and download only what robotFarm does not build. Boost.Mp11 is looked up in another way and
    needs its own variable. The patch accepts any Abseil, because Abseil's package matches one exact
    version. The FlatBuffers code in the sources is tied to the version that generated it, so the
    build generates it again. ONNX stays ONNX Runtime's own: ONNX Runtime patches it and adds its own
    operators to ONNX's process-wide list, which would fail when a program loads both the C++ library
    and the wheel's module.

    It treats warnings as errors, and GCC 15 warns falsely inside its own <format> header, so
    --compile-no-warning-as-error turns that off. Many of its CUDA kernels take 5 to 6 GB each to
    compile, where a parallel job is sized for 4 GB, so it compiles one file per 8 GB of the
    machine's memory, with one thread per nvcc. CMAKE_BUILD_PARALLEL_LEVEL still limits it too. FP4 QMoE is off: 320 kernels of over 4 GB each, for 4-bit mixture-of-experts
    language models on data center GPUs.

    The wheel is republished as the onnxruntime that dependents (boxmot) require, and
    onnxruntime-gpu aliases it. ]]
set(ONNXRUNTIME_VERSION 1.32.0)
set(ONNXRUNTIME_WHEEL_VERSION ${ONNXRUNTIME_VERSION}+${ROBOT_FARM_WHEEL_LABEL})

cmake_host_system_information(RESULT ONNXRUNTIME_COMPILE_JOBS QUERY TOTAL_PHYSICAL_MEMORY)
math(EXPR ONNXRUNTIME_COMPILE_JOBS "${ONNXRUNTIME_COMPILE_JOBS} / (8 * 1024)")
if(ONNXRUNTIME_COMPILE_JOBS LESS 1)
  set(ONNXRUNTIME_COMPILE_JOBS 1)
endif()

robot_farm_add_project(OnnxRuntimeExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/microsoft/onnxruntime/archive/refs/tags/v${ONNXRUNTIME_VERSION}.tar.gz"
  URL_HASH SHA256=8bb6dde72d89509b8c014a440bf113505d86af99e8f143da3de1a3feb8132561
  PATCH onnxruntime.patch
  SOURCE_SUBDIR cmake
  BUILD_COMMAND ${ROBOT_FARM_PYTHON} <SOURCE_DIR>/onnxruntime/core/flatbuffers/schema/compile_schema.py
      --flatc ${CMAKE_INSTALL_PREFIX}/bin/flatc
      --language cpp
    COMMAND ${ROBOT_FARM_PYTHON} <SOURCE_DIR>/onnxruntime/lora/adapter_format/compile_schema.py
      --flatc ${CMAKE_INSTALL_PREFIX}/bin/flatc
      --language cpp
    COMMAND ${CMAKE_COMMAND} --build <BINARY_DIR>
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${CMAKE_COMMAND} -E chdir <BINARY_DIR>
      ${ROBOT_FARM_PYTHON} <SOURCE_DIR>/setup.py bdist_wheel
        --wheel_name_suffix=gpu
        --cuda_version=${CMAKE_CUDA_COMPILER_VERSION}
        --dist-dir <BINARY_DIR>/upstream
    COMMAND ${ROBOT_FARM_ADOPT}
      --name onnxruntime
      --upstream-name onnxruntime-gpu
      --version ${ONNXRUNTIME_WHEEL_VERSION}
      --rpath ${CMAKE_INSTALL_PREFIX}/lib:${CMAKE_INSTALL_PREFIX}/lib/TensorRT-Enterprise/lib
      <BINARY_DIR>/upstream
    COMMAND ${ROBOT_FARM_PACK}
      --name onnxruntime-gpu
      --version ${ONNXRUNTIME_WHEEL_VERSION}
      --requires onnxruntime==${ONNXRUNTIME_WHEEL_VERSION}
      --pure
  DEPENDS
    AbseilExternalProject
    BoostExternalProject
    Eigen3ExternalProject
    FlatBuffersExternalProject
    NlohmannJsonExternalProject
    ProtobufExternalProject
    Pybind11ExternalProject
    TensorRTExternalProject
  CMAKE_ARGS
    --compile-no-warning-as-error
    -DBUILD_SHARED_LIBS:BOOL=OFF
    -DCMAKE_JOB_POOL_COMPILE:STRING=compile
    -DCMAKE_JOB_POOLS:STRING=compile=${ONNXRUNTIME_COMPILE_JOBS}
    -DFETCHCONTENT_SOURCE_DIR_MP11:PATH=${CMAKE_INSTALL_PREFIX}
    -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE:STRING=ALWAYS
    -Donnxruntime_BUILD_SHARED_LIB:BOOL=ON
    -Donnxruntime_BUILD_UNIT_TESTS:BOOL=OFF
    -Donnxruntime_ENABLE_PYTHON:BOOL=ON
    -Donnxruntime_NVCC_THREADS:STRING=1
    -Donnxruntime_TENSORRT_HOME:PATH=${CMAKE_INSTALL_PREFIX}/lib/TensorRT-Enterprise
    -Donnxruntime_USE_CUDA:BOOL=ON
    -Donnxruntime_USE_FP4_QMOE:BOOL=OFF
    -Donnxruntime_USE_TENSORRT:BOOL=ON
    -Donnxruntime_USE_TENSORRT_BUILTIN_PARSER:BOOL=ON)
