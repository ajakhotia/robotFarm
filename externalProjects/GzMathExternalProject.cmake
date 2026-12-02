robot_farm_add_project(GzMathExternalProject
  URL "https://github.com/gazebosim/gz-math/archive/refs/tags/gz-math9_9.2.0.tar.gz"
  DEPENDS
    Eigen3ExternalProject
    GzCmakeExternalProject
    GzUtilsExternalProject)
