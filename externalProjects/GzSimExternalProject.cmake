set(GZ_SIM_VERSION 10.5.0)

robot_farm_add_project(GzSimExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/gazebosim/gz-sim/archive/refs/tags/gz-sim10_${GZ_SIM_VERSION}.tar.gz"
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name gz-sim10
      --version ${GZ_SIM_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --requires gz-math9
      --requires sdformat16
      --root ${CMAKE_INSTALL_PREFIX}/lib/python
      gz/sim* gz/common*
  DEPENDS
    GzCmakeExternalProject
    GzCommonExternalProject
    GzFuelToolsExternalProject
    GzGuiExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzPhysicsExternalProject
    GzPluginExternalProject
    GzRenderingExternalProject
    GzSensorsExternalProject
    GzToolsExternalProject
    GzTransportExternalProject
    GzUtilsExternalProject
    ProtobufExternalProject
    SdformatExternalProject)
