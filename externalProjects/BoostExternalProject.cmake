robot_farm_add_project(BoostExternalProject
  URL "https://github.com/boostorg/boost/releases/download/boost-1.93.0/boost-1.93.0-cmake.tar.gz"
  DEPENDS
    Python3ExternalProject
  CMAKE_ARGS
    -DBOOST_ENABLE_MPI:BOOL=ON
    -DBOOST_ENABLE_PYTHON:BOOL=ON)
