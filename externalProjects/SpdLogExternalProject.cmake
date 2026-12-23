robot_farm_add_project(SpdLogExternalProject
  URL "https://github.com/gabime/spdlog/archive/refs/tags/v1.17.0.tar.gz"
  DEPENDS
    FmtExternalProject
  CMAKE_ARGS
    -DSPDLOG_BUILD_SHARED:BOOL=${BUILD_SHARED_LIBS}
    # The bundled fmt would clash with the prefix's in a process that uses both.
    -DSPDLOG_FMT_EXTERNAL:BOOL=ON)
