robot_farm_add_project(BoostExternalProject
  URL "https://github.com/boostorg/boost/releases/download/boost-1.93.0/boost-1.93.0-cmake.tar.gz"
  URL_HASH SHA256=6c13d1746f4b84a860f584a525eaaf7a6f12293be674d84df2298f73a26fa47a
  DEPENDS
    Python3ExternalProject
  CMAKE_ARGS
    -DBOOST_ENABLE_MPI:BOOL=ON
    -DBOOST_ENABLE_PYTHON:BOOL=ON)
