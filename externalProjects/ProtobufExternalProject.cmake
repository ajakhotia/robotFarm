robot_farm_add_project(ProtobufExternalProject
  URL "https://github.com/protocolbuffers/protobuf/releases/download/v35.1/protobuf-35.1.tar.gz"
  URL_HASH SHA256=f0b6838e7522a8da96126d487068c959bc624926368f3024ac8fd03abd0a1ac4
  DEPENDS
    AbseilExternalProject
  CMAKE_ARGS
    -Dprotobuf_LOCAL_DEPENDENCIES_ONLY:BOOL=ON
    -Dprotobuf_BUILD_TESTS:BOOL=${BUILD_TESTING})
