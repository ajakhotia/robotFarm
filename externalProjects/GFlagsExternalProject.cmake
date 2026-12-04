robot_farm_add_project(GFlagsExternalProject
  URL "https://github.com/gflags/gflags/archive/refs/tags/v2.3.1.tar.gz"
  CMAKE_ARGS
    -DBUILD_STATIC_LIBS:BOOL=$<NOT:$<BOOL:${BUILD_SHARED_LIBS}>>
    -DBUILD_gflags_LIB:BOOL=ON
    -DBUILD_gflags_nothreads_LIB:BOOL=ON
    -DINSTALL_SHARED_LIBS:BOOL=${BUILD_SHARED_LIBS}
    -DINSTALL_STATIC_LIBS:BOOL=$<NOT:$<BOOL:${BUILD_SHARED_LIBS}>>)
