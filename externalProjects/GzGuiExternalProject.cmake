robot_farm_add_project(GzGuiExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-gui/archive/refs/tags/gz-gui10_10.0.0.tar.gz"
  URL_HASH SHA256=b5dd33aa20c43e34bbaf2c0c00a5bf5643f31d7808b52a38e90107b32f31b1c3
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
