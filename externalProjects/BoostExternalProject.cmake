if(TARGET BoostExternalProject)
  return()
endif()

include(ExternalProject)
include(${CMAKE_CURRENT_LIST_DIR}/Python3ExternalProject.cmake)

option(ROBOT_FARM_SKIP_BoostExternalProject "Forcefully skip Boost" OFF)

if(ROBOT_FARM_SKIP_BoostExternalProject)
  add_custom_target(BoostExternalProject)
else()
  list(APPEND ROBOT_FARM_BUILD_LIST BoostExternalProject)

  set(ROBOT_FARM_BOOST_URL
    "https://github.com/boostorg/boost/releases/download/boost-1.91.0-1/boost-1.91.0-1-cmake.tar.gz"
    CACHE STRING "URL of the Boost source archive")

  # The patch makes Boost.Locale configure under CMake 4.5; upstream has it after 1.92.
  if(ROBOT_FARM_BOOST_URL MATCHES "boost-1\\.91\\.0-1-cmake\\.tar\\.gz$")
    set(ROBOT_FARM_BOOST_PATCH_COMMAND
      PATCH_COMMAND patch -p1 -i ${CMAKE_SOURCE_DIR}/patches/boost.patch)
  else()
    set(ROBOT_FARM_BOOST_PATCH_COMMAND "")
  endif()

  externalproject_add(BoostExternalProject
    PREFIX ${CMAKE_CURRENT_BINARY_DIR}/boost
    URL ${ROBOT_FARM_BOOST_URL}
    DOWNLOAD_NO_PROGRESS ON
    ${ROBOT_FARM_BOOST_PATCH_COMMAND}
    LIST_SEPARATOR "${ROBOT_FARM_LIST_SEPARATOR}"
    CMAKE_ARGS
    ${ROBOT_FARM_FORWARDED_CMAKE_ARGS}
    -DBOOST_ENABLE_MPI:BOOL=ON
    -DBOOST_ENABLE_PYTHON:BOOL=ON)
endif()

add_dependencies(BoostExternalProject Python3ExternalProject)
