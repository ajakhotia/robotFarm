# pybind11 connects C++ to Python. CMake downloads it, because robotFarm does not include it.
include(FetchContent)

fetchcontent_declare(pybind11
  URL https://github.com/pybind/pybind11/archive/refs/tags/v3.1.0.tar.gz
  URL_HASH SHA256=ef712655692a2e9bf7bb7874c022564a45f91d847ddee987e720cd9e28849665)

find_package(Python 3.14 EXACT REQUIRED COMPONENTS Interpreter Development.Module)
fetchcontent_makeavailable(pybind11)


#[[ The Python module "example_project_engine", which gives Python the C++ engine. It is put where
    Python looks for installed modules: in lib/python3.14/site-packages of the build directory, and
    of the install directory. ]]
pybind11_add_module(example_project_engine
  engineBindings.cpp)

target_link_libraries(example_project_engine
  PRIVATE exampleProject::engine)

target_compile_options(example_project_engine
  PRIVATE $<$<CXX_COMPILER_ID:Clang>:-Wall -Wextra -pedantic -Werror>
  PRIVATE $<$<CXX_COMPILER_ID:GNU>:-Wall -Wextra -pedantic -Werror>)

set_target_properties(example_project_engine PROPERTIES
  LIBRARY_OUTPUT_DIRECTORY ${PROJECT_BINARY_DIR}/lib/python3.14/site-packages
  INSTALL_RPATH_USE_LINK_PATH ON)

# Create the build directory's Python environment before putting the module into it.
add_dependencies(example_project_engine pythonEnvironment)

install(TARGETS example_project_engine DESTINATION lib/python3.14/site-packages)
