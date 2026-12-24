set(SDFORMAT_VERSION 16.1.0)

robot_farm_add_project(SdformatExternalProject
  WHEEL
  URL "https://github.com/gazebosim/sdformat/archive/refs/tags/sdformat16_${SDFORMAT_VERSION}.tar.gz"
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name sdformat16
      --version ${SDFORMAT_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --requires gz-math9
      --root ${CMAKE_INSTALL_PREFIX}/lib/python
      sdformat*
  DEPENDS
    GzCmakeExternalProject
    GzMathExternalProject
    GzToolsExternalProject
    GzUtilsExternalProject)
