robot_farm_add_project(GzLaunchExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-launch/archive/refs/tags/gz-launch9_9.0.1.tar.gz"
  DEPENDS
    GFlagsExternalProject
    GzCmakeExternalProject
    GzCommonExternalProject
    GzGuiExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzPluginExternalProject
    GzSimExternalProject
    GzToolsExternalProject
    GzTransportExternalProject)
