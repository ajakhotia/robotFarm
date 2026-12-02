robot_farm_add_project(GzGuiExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-gui/archive/refs/tags/gz-gui10_10.0.0.tar.gz"
  DEPENDS
    GzCmakeExternalProject
    GzCommonExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzPluginExternalProject
    GzRenderingExternalProject
    GzToolsExternalProject
    GzTransportExternalProject
    GzUtilsExternalProject
    ProtobufExternalProject)
