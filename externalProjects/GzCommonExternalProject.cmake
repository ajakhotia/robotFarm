robot_farm_add_project(GzCommonExternalProject
  URL "https://github.com/gazebosim/gz-common/archive/refs/tags/gz-common7_7.3.1.tar.gz"
  URL_HASH SHA256=90e7d2e8e62788111b6005431383c855759c2e6e12417270b1f1f3804c60bacb
  DEPENDS
    AssimpExternalProject
    GdalExternalProject
    GzCmakeExternalProject
    GzMathExternalProject
    GzUtilsExternalProject
    SpdLogExternalProject)
