# Upstream probes for DART's contact surface header as C++14, which current DART and Eigen headers no
# longer compile as; a failed probe silently drops per-contact friction and compliance.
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
    SdformatExternalProject
  CMAKE_ARGS
    -DDART_HAS_CONTACT_SURFACE_HEADER:BOOL=ON)
