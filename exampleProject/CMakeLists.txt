# This file describes the C++ build. You run it with cmake; uv runs it for you.

cmake_minimum_required(VERSION 3.27)
project(exampleProject VERSION 0.1.0 LANGUAGES CXX)

# uv sets SKBUILD when it runs this build to make the Python module, which needs no tests.
if(NOT SKBUILD)
  include(CTest)
endif()

# Each directory with C++ code has its own CMakeLists.txt. Add a line here for each new one.
add_subdirectory(src/example_project/engine)


#[[ Let other CMake projects use this one: find_package(exampleProject) gives them the library as
    exampleProject::engine. ]]
if(NOT SKBUILD)
  include(CMakePackageConfigHelpers)

  install(EXPORT exampleProjectTargets
    NAMESPACE exampleProject::
    DESTINATION lib/cmake/exampleProject)

  write_basic_package_version_file(
    cmake/exampleProjectConfigVersion.cmake
    COMPATIBILITY SameMajorVersion)

  configure_package_config_file(
    cmake/exampleProjectConfig.cmake.in
    cmake/exampleProjectConfig.cmake
    INSTALL_DESTINATION lib/cmake/exampleProject)

  install(
    FILES
      ${PROJECT_BINARY_DIR}/cmake/exampleProjectConfig.cmake
      ${PROJECT_BINARY_DIR}/cmake/exampleProjectConfigVersion.cmake
    DESTINATION lib/cmake/exampleProject)
endif()


#[[ Make the build directory and the install directory Python virtual environments too. The Python
    and the C++ programs then sit side by side in their bin/ directory, and a Python program finds a
    C++ program next to its own interpreter. ]]
if(NOT SKBUILD)
  # The build directory uses the Python files in src/ directly (--editable), so this runs again only
  # when the C++ code or pyproject.toml changes. --allow-existing keeps what CMake put there.
  add_custom_command(
    OUTPUT
      pythonEnvironment.stamp
    COMMAND
      uv venv --quiet --allow-existing ${PROJECT_BINARY_DIR}
    COMMAND
      uv pip install --quiet --python ${PROJECT_BINARY_DIR} --editable ${PROJECT_SOURCE_DIR}
    COMMAND
      ${CMAKE_COMMAND} -E touch ${PROJECT_BINARY_DIR}/pythonEnvironment.stamp
    DEPENDS
      exampleProject::engine
      src/example_project/engine/src/bindings.cpp
      pyproject.toml
    WORKING_DIRECTORY
      ${PROJECT_SOURCE_DIR}
    COMMENT
      "Installing the Python project into the build directory"
    VERBATIM)

  add_custom_target(pythonEnvironment ALL
    DEPENDS
      pythonEnvironment.stamp)

  # The install directory gets its own copy, so it keeps working without this repository.
  # --reinstall-package replaces an earlier copy that has the same version number.
  install(CODE [[
    execute_process(
      COMMAND
        uv venv --quiet --allow-existing ${CMAKE_INSTALL_PREFIX}
      COMMAND_ERROR_IS_FATAL
        ANY)]])
  install(CODE "
    execute_process(
      COMMAND
        uv pip install --quiet --python \${CMAKE_INSTALL_PREFIX}
          --reinstall-package example-project ${PROJECT_SOURCE_DIR}
      WORKING_DIRECTORY
        ${PROJECT_SOURCE_DIR}
      COMMAND_ERROR_IS_FATAL
        ANY)")
endif()
