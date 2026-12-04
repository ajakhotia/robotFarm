robot_farm_add_project(FlatBuffersExternalProject
  URL "https://github.com/google/flatbuffers/archive/refs/tags/v25.12.19.tar.gz"
  CMAKE_ARGS
    -DFLATBUFFERS_BUILD_SHAREDLIB:BOOL=${BUILD_SHARED_LIBS}
    # Unit tests fail with warnings.
    -DFLATBUFFERS_BUILD_TESTS:BOOL=OFF)
