robot_farm_add_project(AbseilExternalProject
  URL "https://github.com/abseil/abseil-cpp/archive/refs/tags/20260817.0.tar.gz"
  URL_HASH SHA256=f7e05179df39c45434cad433f5783840bb3788ef322976f9138bc6b72b3a107d
  DEPENDS
    GoogleTestExternalProject
  CMAKE_ARGS
    -DABSL_FIND_GOOGLETEST:BOOL=ON)
