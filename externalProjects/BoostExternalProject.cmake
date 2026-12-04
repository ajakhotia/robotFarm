# The patch makes Boost.Locale configure under CMake 4.5; upstream has it after 1.92.
robot_farm_add_project(BoostExternalProject
  URL "https://github.com/boostorg/boost/releases/download/boost-1.91.0-1/boost-1.91.0-1-cmake.tar.gz"
  PATCH boost.patch
  DEPENDS
    Python3ExternalProject
  CMAKE_ARGS
    -DBOOST_ENABLE_MPI:BOOL=ON
    -DBOOST_ENABLE_PYTHON:BOOL=ON)
