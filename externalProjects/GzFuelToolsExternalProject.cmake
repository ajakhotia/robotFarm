robot_farm_add_project(GzFuelToolsExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-fuel-tools/archive/refs/tags/gz-fuel-tools11_11.0.0.tar.gz"
  DEPENDS
    GFlagsExternalProject
    GzCmakeExternalProject
    GzCommonExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzToolsExternalProject
    GzUtilsExternalProject)
