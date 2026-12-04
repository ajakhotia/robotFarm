robot_farm_add_project(GzTransportExternalProject
  URL "https://github.com/gazebosim/gz-transport/archive/refs/tags/gz-transport15_15.1.0.tar.gz"
  DEPENDS
    GzCmakeExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzToolsExternalProject
    GzUtilsExternalProject
    ProtobufExternalProject
    ZenohCExternalProject
    ZenohCppExternalProject
  CMAKE_ARGS
    -DGZ_TRANSPORT_ENABLE_ZENOH:BOOL=ON)
