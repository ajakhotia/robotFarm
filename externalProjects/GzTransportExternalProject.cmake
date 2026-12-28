set(GZ_TRANSPORT_VERSION 15.1.0)

robot_farm_add_project(GzTransportExternalProject
  WHEEL
  URL "https://github.com/gazebosim/gz-transport/archive/refs/tags/gz-transport15_${GZ_TRANSPORT_VERSION}.tar.gz"
  URL_HASH SHA256=8191adf883aaea97d3eba95b7a0f4fba9c0407b5e44ae5c23b673522fb827334
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name gz-transport15
      --version ${GZ_TRANSPORT_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --requires gz-msgs12
      --root ${CMAKE_INSTALL_PREFIX}/lib/python
      gz/transport*
  DEPENDS
    GzCmakeExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzToolsExternalProject
    GzUtilsExternalProject
    ProtobufExternalProject
    Pybind11ExternalProject
    ZenohCExternalProject
    ZenohCppExternalProject
  CMAKE_ARGS
    -DGZ_TRANSPORT_ENABLE_ZENOH:BOOL=ON)
