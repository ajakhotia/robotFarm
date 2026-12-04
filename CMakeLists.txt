cmake_minimum_required(VERSION 3.22)

include(${CMAKE_CURRENT_SOURCE_DIR}/external/infraCommons/cmake/utilities/forwardedCacheArgs.cmake)

# Record the user's -D entries now: project() erases their command-line marker.
capture_user_cache_entries(OUTPUT_VARIABLE ROBOT_FARM_USER_CACHE_ENTRIES)

project(robotFarm VERSION 0.1.0.0 LANGUAGES C CXX CUDA Fortran)

# Date extracted files at extraction time so a changed archive triggers a rebuild.
if(CMAKE_VERSION VERSION_GREATER_EQUAL 3.24.1)
  cmake_policy(SET CMP0135 NEW)
endif()

# Tooling and image targets belong to the top-level build only.
if(PROJECT_IS_TOP_LEVEL)
  add_subdirectory(external)
  add_subdirectory(docker)
endif()

set(BUILD_SHARED_LIBS OFF CACHE BOOL "Global flag to build shared libraries [Default: OFF]")
set(BUILD_TESTING OFF CACHE BOOL "Global flag used by CTest [Default: OFF]")
set(CMAKE_BUILD_TYPE "Release" CACHE STRING "Cmake build type [Default: Release]")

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

if(CMAKE_INSTALL_PREFIX)
  list(PREPEND CMAKE_PREFIX_PATH ${CMAKE_INSTALL_PREFIX})
endif()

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
    CMAKE_PREFIX_PATH)

set(ROBOT_FARM_REQUESTED_BUILD_LIST
  AbseilExternalProject
  ArduPilotExternalProject
  ArduPilotGazeboExternalProject
  BoostExternalProject
  CapnprotoExternalProject
  CeresSolverExternalProject
  CudssExternalProject
  Eigen3ExternalProject
  FlatBuffersExternalProject
  GFlagsExternalProject
  GazeboExternalProject
  GlogExternalProject
  GoogleTestExternalProject
  GsoapExternalProject
  GzCmakeExternalProject
  GzCommonExternalProject
  GzFuelToolsExternalProject
  GzGuiExternalProject
  GzLaunchExternalProject
  GzMathExternalProject
  GzMsgsExternalProject
  GzPhysicsExternalProject
  GzPluginExternalProject
  GzRenderingExternalProject
  GzSensorsExternalProject
  GzSimExternalProject
  GzToolsExternalProject
  GzTransportExternalProject
  GzUtilsExternalProject
  NlohmannJsonExternalProject
  OatppExternalProject
  OatppWebSocketExternalProject
  OgreExternalProject
  OnnxRuntimeExternalProject
  OpenCVExternalProject
  ProtobufExternalProject
  Python3ExternalProject
  PyTorchExternalProject
  SdformatExternalProject
  SfmlExternalProject
  SpdLogExternalProject
  SuiteSparseExternalProject
  TensorRTExternalProject
  TorchTensorRTExternalProject
  TorchVisionExternalProject
  VTKExternalProject
  ZenohCExternalProject
  ZenohCppExternalProject
  CACHE STRING
  "Semi-colon separated list of projects requested by the user. Default includes all")

set(ROBOT_FARM_PROJECT_DIR ${CMAKE_CURRENT_SOURCE_DIR}/externalProjects)
set(ROBOT_FARM_PATCH_DIR ${CMAKE_CURRENT_SOURCE_DIR}/patches)
include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/robotFarmAddProject.cmake)
include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/robotFarmPython.cmake)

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

add_custom_command(
  OUTPUT ${CMAKE_INSTALL_PREFIX}/systemDependencies.txt
  COMMAND ${CMAKE_COMMAND} -E copy ${CMAKE_CURRENT_BINARY_DIR}/systemDependencies.txt ${CMAKE_INSTALL_PREFIX}/systemDependencies.txt
  DEPENDS ${CMAKE_CURRENT_BINARY_DIR}/systemDependencies.txt
  COMMENT "Installing ${CMAKE_CURRENT_BINARY_DIR}/systemDependencies.txt to ${CMAKE_INSTALL_PREFIX}/systemDependencies.txt")

add_custom_target(systemDependenciesManifest ALL DEPENDS ${CMAKE_INSTALL_PREFIX}/systemDependencies.txt)
