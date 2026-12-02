robot_farm_add_project(AbseilExternalProject
  URL "https://github.com/abseil/abseil-cpp/archive/refs/tags/20260817.0.tar.gz"
  DEPENDS
    GoogleTestExternalProject
  CMAKE_ARGS
    -DABSL_FIND_GOOGLETEST:BOOL=ON)
