robot_farm_add_project(GzFuelToolsExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-fuel-tools/archive/refs/tags/gz-fuel-tools11_11.0.0.tar.gz"
  URL_HASH SHA256=508ee5f0c8e9ab43effa6ce307736f146914bb22580cd154d7e09b67e4838c54
  DEPENDS
    GFlagsExternalProject
    GzCmakeExternalProject
    GzCommonExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzToolsExternalProject
    GzUtilsExternalProject)
