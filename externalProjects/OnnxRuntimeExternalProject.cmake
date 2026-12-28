#[[ The C++ library and, from the same build, the Python wheel, with the CUDA and TensorRT
    providers.

    FETCHCONTENT_TRY_FIND_PACKAGE_MODE makes it use robotFarm's libraries, ONNX, protobuf and Abseil
    among them, and download only what robotFarm does not build. Boost.Mp11 is looked up in another
    way and needs its own variable. The FlatBuffers code in the sources is tied to the version that
    generated it, so the build generates it again. onnxruntime_USE_FULL_PROTOBUF matches the protobuf
    that ONNX uses.

    The patch does three things. It accepts any Abseil, because Abseil's package matches one exact
    version. It makes the Python module load libonnxruntime. Upstream compiles a whole second ONNX
    Runtime into the module; a program that loaded both would add ONNX Runtime's operators to the
    shared ONNX twice, which ONNX refuses. And it adds onnxruntime_CUDA_KERNEL_JOB_POOL, the job pool
    that the largest CUDA kernels compile in.

    It treats warnings as errors, and GCC 15 warns falsely inside its own <format> header, so
    --compile-no-warning-as-error turns that off. Its largest CUDA kernels take 3 to 8 GB each to
    compile, so ROBOT_FARM_ONNXRUNTIME_KERNEL_JOBS can limit how many compile at once while the rest
    of the build keeps every job. Each nvcc runs one thread, so that one job is one compile. FP4
    QMoE is off: 320 more kernels of over 4 GB each, for 4-bit mixture-of-experts language models on
    data center GPUs.

    The wheel is republished as the onnxruntime that dependents (boxmot) require, and
    onnxruntime-gpu aliases it. ]]
set(ONNXRUNTIME_VERSION 1.32.0)
set(ONNXRUNTIME_WHEEL_VERSION ${ONNXRUNTIME_VERSION}+${ROBOT_FARM_WHEEL_LABEL})

if(ROBOT_FARM_ONNXRUNTIME_KERNEL_JOBS)
  set(ONNXRUNTIME_JOB_POOL
    -DCMAKE_JOB_POOLS:STRING=kernels=${ROBOT_FARM_ONNXRUNTIME_KERNEL_JOBS}
    -Donnxruntime_CUDA_KERNEL_JOB_POOL:STRING=kernels)
endif()

robot_farm_add_project(OnnxRuntimeExternalProject
  SHARED_ONLY
  HEAVY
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
      --exclude libonnxruntime*.so*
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
    OnnxExternalProject
    ProtobufExternalProject
    Pybind11ExternalProject
    TensorRTExternalProject
  CMAKE_ARGS
    --compile-no-warning-as-error
    -DBUILD_SHARED_LIBS:BOOL=OFF
    ${ONNXRUNTIME_JOB_POOL}
    -DFETCHCONTENT_SOURCE_DIR_MP11:PATH=${CMAKE_INSTALL_PREFIX}
    -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE:STRING=ALWAYS
    -Donnxruntime_BUILD_SHARED_LIB:BOOL=ON
    -Donnxruntime_BUILD_UNIT_TESTS:BOOL=OFF
    -Donnxruntime_ENABLE_PYTHON:BOOL=ON
    -Donnxruntime_NVCC_THREADS:STRING=1
    -Donnxruntime_TENSORRT_HOME:PATH=${CMAKE_INSTALL_PREFIX}/lib/TensorRT-Enterprise
    -Donnxruntime_USE_CUDA:BOOL=ON
    -Donnxruntime_USE_FP4_QMOE:BOOL=OFF
    -Donnxruntime_USE_FULL_PROTOBUF:BOOL=ON
    -Donnxruntime_USE_TENSORRT:BOOL=ON
    -Donnxruntime_USE_TENSORRT_BUILTIN_PARSER:BOOL=ON)
