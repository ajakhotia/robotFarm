set(GZ_MSGS_VERSION 12.0.2)

robot_farm_add_project(GzMsgsExternalProject
  WHEEL
  URL "https://github.com/gazebosim/gz-msgs/archive/refs/tags/gz-msgs12_${GZ_MSGS_VERSION}.tar.gz"
  URL_HASH SHA256=886e32cc3fe57237e56a0026e1468bd26b728a58c1b867f78ba3f153483e70dc
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name gz-msgs12
      --version ${GZ_MSGS_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --requires protobuf
      --root ${CMAKE_INSTALL_PREFIX}/lib/python
      gz/msgs*
  DEPENDS
    GzCmakeExternalProject
    GzMathExternalProject
    GzToolsExternalProject
    ProtobufExternalProject
    ProtobufPythonExternalProject)
