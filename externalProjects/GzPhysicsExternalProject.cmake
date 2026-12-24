robot_farm_add_project(GzPhysicsExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-physics/archive/refs/tags/gz-physics9_9.4.0.tar.gz"
  URL_HASH SHA256=31f2b4862590c1133fc8ca55efe019477c0bc51cc6a13d0a820a94162ba012ff
  DEPENDS
    DartExternalProject
    Eigen3ExternalProject
    GzCmakeExternalProject
    GzCommonExternalProject
    GzMathExternalProject
    GzPluginExternalProject
    GzUtilsExternalProject
    SdformatExternalProject)
