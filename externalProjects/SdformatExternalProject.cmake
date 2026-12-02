robot_farm_add_project(SdformatExternalProject
  URL "https://github.com/gazebosim/sdformat/archive/refs/tags/sdformat16_16.1.0.tar.gz"
  DEPENDS
    GzCmakeExternalProject
    GzMathExternalProject
    GzToolsExternalProject
    GzUtilsExternalProject)
