robot_farm_add_project(GzPhysicsExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-physics/archive/refs/tags/gz-physics9_9.4.0.tar.gz"
  DEPENDS
    DartExternalProject
    Eigen3ExternalProject
    GzCmakeExternalProject
    GzCommonExternalProject
    GzMathExternalProject
    GzPluginExternalProject
    GzUtilsExternalProject
    SdformatExternalProject)
