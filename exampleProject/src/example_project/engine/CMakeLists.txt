find_package(onnxruntime REQUIRED)

# The library, which knows nothing about Python.
add_library(engine STATIC
  inferenceEngine.cpp
  inferenceEngine.hpp)
target_compile_features(engine PUBLIC cxx_std_20)
target_include_directories(engine PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(engine PRIVATE onnxruntime::onnxruntime)
set_target_properties(engine PROPERTIES POSITION_INDEPENDENT_CODE ON)

# A C++ program that uses it.
add_executable(runInference
  runInference.cpp)
target_link_libraries(runInference PRIVATE engine)
set_target_properties(runInference PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${PROJECT_BINARY_DIR}/bin)

# The Python module, compiled only when uv runs this build through scikit-build-core.
if(SKBUILD)
  find_package(pybind11 REQUIRED)

  pybind11_add_module(bindings
    bindings.cpp)
  target_link_libraries(bindings PRIVATE engine)
  install(TARGETS bindings DESTINATION example_project/engine)
endif()
