robot_farm_add_project(SpdLogExternalProject
  URL "https://github.com/gabime/spdlog/archive/refs/tags/v1.17.0.tar.gz"
  CMAKE_ARGS
    -DSPDLOG_BUILD_SHARED:BOOL=${BUILD_SHARED_LIBS})
