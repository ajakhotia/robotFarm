cmake_minimum_required(VERSION 3.27)

include(${CMAKE_CURRENT_SOURCE_DIR}/external/infraCommons/cmake/utilities/forwardedCacheArgs.cmake)

# Record the user's -D entries now: project() erases their command-line marker.
capture_user_cache_entries(OUTPUT_VARIABLE ROBOT_FARM_USER_CACHE_ENTRIES)

project(robotFarm VERSION 0.1.0.0 LANGUAGES C CXX CUDA Fortran)

set(BUILD_SHARED_LIBS OFF CACHE BOOL "Global flag to build shared libraries [Default: OFF]")
set(BUILD_TESTING OFF CACHE BOOL "Global flag used by CTest [Default: OFF]")
# Single-config generators predefine an empty CMAKE_BUILD_TYPE in project(), so fill it when blank.
set(CMAKE_BUILD_TYPE "Release" CACHE STRING "Cmake build type [Default: Release]")
if("${CMAKE_BUILD_TYPE}" STREQUAL "")
  set(CMAKE_BUILD_TYPE "Release" CACHE STRING "Cmake build type [Default: Release]" FORCE)
endif()

# One job per 8 GB of memory by default. CMAKE_BUILD_PARALLEL_LEVEL limits every project, these too.
cmake_host_system_information(RESULT ROBOT_FARM_MEMORY_MIB QUERY TOTAL_PHYSICAL_MEMORY)
math(EXPR ROBOT_FARM_DEFAULT_HEAVY_COMPILE_JOBS "${ROBOT_FARM_MEMORY_MIB} / 8192")
if(ROBOT_FARM_DEFAULT_HEAVY_COMPILE_JOBS EQUAL 0)
  set(ROBOT_FARM_DEFAULT_HEAVY_COMPILE_JOBS 1)
endif()
set(ROBOT_FARM_HEAVY_COMPILE_JOBS ${ROBOT_FARM_DEFAULT_HEAVY_COMPILE_JOBS} CACHE STRING
  "Parallel compile jobs for projects whose files need up to 6 GB each [Default: memory / 8 GB]")
if(NOT ROBOT_FARM_HEAVY_COMPILE_JOBS MATCHES "^[1-9][0-9]*$")
  message(FATAL_ERROR
    "ROBOT_FARM_HEAVY_COMPILE_JOBS must be a positive integer, not \"${ROBOT_FARM_HEAVY_COMPILE_JOBS}\".")
endif()

# Carries list values through ExternalProject_Add (paired with LIST_SEPARATOR).
set(ROBOT_FARM_LIST_SEPARATOR "|")

#[[ Policy imposed on every external project. FORWARD_VARIABLES lists only what this
    build sets or composes; the user's own entries are forwarded automatically, except the
    ROBOT_FARM_ interface consumed here. ]]
set(CMAKE_EXPORT_NO_PACKAGE_REGISTRY ON)
set(CMAKE_EXPORT_PACKAGE_REGISTRY OFF)
set(CMAKE_FIND_USE_PACKAGE_REGISTRY OFF)
set(CMAKE_POLICY_VERSION_MINIMUM 3.5)
set(CMAKE_INSTALL_RPATH "$ORIGIN")
set(CMAKE_INSTALL_RPATH_USE_LINK_PATH ON)

# Binding modules are shared even in static builds, so archives must be PIC.
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

list(PREPEND CMAKE_PREFIX_PATH ${CMAKE_INSTALL_PREFIX})

include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/robotFarmPython.cmake)

compose_forwarded_cache_args(
  OUTPUT_VARIABLE ROBOT_FARM_FORWARDED_CMAKE_ARGS
  LIST_SEPARATOR ${ROBOT_FARM_LIST_SEPARATOR}
  USER_ENTRIES ${ROBOT_FARM_USER_CACHE_ENTRIES}
  EXCLUDE_PREFIXES ROBOT_FARM_
  FORWARD_VARIABLES
    BUILD_SHARED_LIBS
    BUILD_TESTING
    CMAKE_BUILD_TYPE
    CMAKE_EXPORT_NO_PACKAGE_REGISTRY
    CMAKE_EXPORT_PACKAGE_REGISTRY
    CMAKE_FIND_USE_PACKAGE_REGISTRY
    CMAKE_INSTALL_RPATH
    CMAKE_INSTALL_RPATH_USE_LINK_PATH
    CMAKE_POLICY_VERSION_MINIMUM
    CMAKE_POSITION_INDEPENDENT_CODE
    CMAKE_PREFIX_PATH
    Python3_EXECUTABLE
    Python_EXECUTABLE
    PYTHON_EXECUTABLE
    SWIG_EXECUTABLE)

set(ROBOT_FARM_PROJECT_DIR ${CMAKE_CURRENT_SOURCE_DIR}/externalProjects)
set(ROBOT_FARM_PATCH_DIR ${CMAKE_CURRENT_SOURCE_DIR}/patches)

# Every recipe under externalProjects/ is a project; the default build requests them all.
file(GLOB ROBOT_FARM_PROJECTS RELATIVE ${ROBOT_FARM_PROJECT_DIR} CONFIGURE_DEPENDS ${ROBOT_FARM_PROJECT_DIR}/*.cmake)
list(TRANSFORM ROBOT_FARM_PROJECTS REPLACE "\\.cmake$" "")
set(ROBOT_FARM_REQUESTED_BUILD_LIST "${ROBOT_FARM_PROJECTS}" CACHE STRING
  "Projects to build, each the name of a recipe under externalProjects/")

include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/robotFarmAddProject.cmake)

foreach(ROBOT_FARM_PROJECT IN LISTS ROBOT_FARM_REQUESTED_BUILD_LIST)
  include(${ROBOT_FARM_PROJECT_DIR}/${ROBOT_FARM_PROJECT}.cmake)
endforeach()

get_property(ROBOT_FARM_BUILD_LIST GLOBAL PROPERTY ROBOT_FARM_BUILD_LIST)
list(JOIN ROBOT_FARM_REQUESTED_BUILD_LIST "\n\t" ROBOT_FARM_REQUESTED_LINES)
list(JOIN ROBOT_FARM_BUILD_LIST "\n\t" ROBOT_FARM_BUILD_LINES)
message(STATUS "Requested:\n\t${ROBOT_FARM_REQUESTED_LINES}")
message(STATUS "Building, with dependencies and without skipped projects:\n\t${ROBOT_FARM_BUILD_LINES}")

list(JOIN ROBOT_FARM_BUILD_LIST " " ROBOT_FARM_DEPENDENCY_GROUPS)
execute_process(
  COMMAND sh external/infraCommons/tools/extractDependencies.sh ${ROBOT_FARM_DEPENDENCY_GROUPS} systemDependencies.json
  WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
  OUTPUT_VARIABLE ROBOT_FARM_SYSTEM_DEPENDENCY_STR
  COMMAND_ERROR_IS_FATAL ANY)

file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/systemDependencies.txt "${ROBOT_FARM_SYSTEM_DEPENDENCY_STR}")

add_custom_target(systemDependenciesManifest ALL
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
    ${CMAKE_CURRENT_BINARY_DIR}/systemDependencies.txt
    ${CMAKE_INSTALL_PREFIX}/systemDependencies.txt)
