robot_farm_add_project(GzSensorsExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-sensors/archive/refs/tags/gz-sensors10_10.0.2.tar.gz"
  URL_HASH SHA256=f10f872de954977483927e3bff367da8ac1b5e64bc912eb78dcc350bd69d43b3
  DEPENDS
    GzCmakeExternalProject
    GzCommonExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzRenderingExternalProject
    GzToolsExternalProject
    GzTransportExternalProject
    SdformatExternalProject)
