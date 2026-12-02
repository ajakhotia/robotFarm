robot_farm_add_project(GzSensorsExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-sensors/archive/refs/tags/gz-sensors10_10.0.2.tar.gz"
  DEPENDS
    GzCmakeExternalProject
    GzCommonExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzRenderingExternalProject
    GzToolsExternalProject
    GzTransportExternalProject
    SdformatExternalProject)
