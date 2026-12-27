# The libraries the engine uses. CMake looks for them in CMAKE_PREFIX_PATH.
# "1.32" accepts ONNX Runtime 1.32 or a newer 1.x. Without a number, any version is accepted.
find_package(onnxruntime 1.32 REQUIRED)
find_package(Boost CONFIG REQUIRED COMPONENTS program_options)


#[[ The library. It knows nothing about Python.

    PUBLIC settings also apply to every target that links to the library; PRIVATE ones apply only to
    the library itself. The compile options report every likely mistake and stop the build until it
    is fixed. ]]
add_library(engine
  src/inferenceEngine.cpp)

add_library(exampleProject::engine ALIAS engine)

# The headers are in include/ here while building, and in include/ of the install directory after
# "cmake --install".
target_include_directories(engine
  PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  PUBLIC $<INSTALL_INTERFACE:include>)

target_link_libraries(engine
  PUBLIC onnxruntime::onnxruntime)

target_compile_features(engine
  PUBLIC cxx_std_23)

target_compile_options(engine
  PRIVATE $<$<CXX_COMPILER_ID:Clang>:-Wall -Wextra -pedantic -Werror>
  PRIVATE $<$<CXX_COMPILER_ID:GNU>:-Wall -Wextra -pedantic -Werror>)

# The Python module is a shared library, which can only contain relocatable code.
set_target_properties(engine PROPERTIES
  POSITION_INDEPENDENT_CODE ON)


#[[ A C++ program that uses the library. It is built in build/bin and installed in bin/. ]]
add_executable(runInference
  src/runInference.cpp)

target_link_libraries(runInference
  PRIVATE exampleProject::engine
  PRIVATE Boost::program_options)

target_compile_options(runInference
  PRIVATE $<$<CXX_COMPILER_ID:Clang>:-Wall -Wextra -pedantic -Werror>
  PRIVATE $<$<CXX_COMPILER_ID:GNU>:-Wall -Wextra -pedantic -Werror>)

# INSTALL_RPATH_USE_LINK_PATH: the installed program remembers where robotFarm's libraries are.
set_target_properties(runInference PROPERTIES
  RUNTIME_OUTPUT_DIRECTORY ${PROJECT_BINARY_DIR}/bin
  INSTALL_RPATH_USE_LINK_PATH ON)


#[[ Install the library, its headers and the program, for people and for other CMake projects. ]]
if(NOT SKBUILD)
  install(TARGETS engine runInference EXPORT exampleProjectTargets)
  install(DIRECTORY include/ TYPE INCLUDE)
endif()


#[[ The Python module "example_project.engine.bindings", compiled only when uv runs this build. ]]
if(SKBUILD)
  find_package(pybind11 REQUIRED)

  pybind11_add_module(bindings
    src/bindings.cpp)

  target_link_libraries(bindings
    PRIVATE exampleProject::engine)

  target_compile_options(bindings
    PRIVATE $<$<CXX_COMPILER_ID:Clang>:-Wall -Wextra -pedantic -Werror>
    PRIVATE $<$<CXX_COMPILER_ID:GNU>:-Wall -Wextra -pedantic -Werror>)

  set_target_properties(bindings PROPERTIES
    INSTALL_RPATH_USE_LINK_PATH ON)

  install(TARGETS bindings DESTINATION example_project/engine)
endif()


if(BUILD_TESTING)
  add_subdirectory(test)
endif()
