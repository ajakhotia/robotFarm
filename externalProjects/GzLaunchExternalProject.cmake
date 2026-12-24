robot_farm_add_project(GzLaunchExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-launch/archive/refs/tags/gz-launch9_9.0.1.tar.gz"
  URL_HASH SHA256=3dfe32cac8b1f5d7cb89592964c89c5401c19dc475b4f8b0833fc16bdf517594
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
