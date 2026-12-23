robot_farm_add_project(GzCommonExternalProject
  URL "https://github.com/gazebosim/gz-common/archive/refs/tags/gz-common7_7.3.1.tar.gz"
  DEPENDS
    AssimpExternalProject
    GdalExternalProject
    GzCmakeExternalProject
    GzMathExternalProject
    GzUtilsExternalProject
    SpdLogExternalProject)
