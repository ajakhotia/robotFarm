robot_farm_add_project(GzUtilsExternalProject
  URL "https://github.com/gazebosim/gz-utils/archive/refs/tags/gz-utils4_4.0.0.tar.gz"
  URL_HASH SHA256=b06a179ea4297be8b8d09ea7a5d3d45059a3e4030c1bd256afc62f997cc992ed
  DEPENDS
    GzCmakeExternalProject
    SpdLogExternalProject)
