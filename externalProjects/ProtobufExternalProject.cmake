robot_farm_add_project(ProtobufExternalProject
  URL "https://github.com/protocolbuffers/protobuf/releases/download/v35.1/protobuf-35.1.tar.gz"
  DEPENDS
    AbseilExternalProject
  CMAKE_ARGS
    -Dprotobuf_LOCAL_DEPENDENCIES_ONLY:BOOL=ON
    -Dprotobuf_BUILD_TESTS:BOOL=$<BOOL:${BUILD_TESTING}>)
