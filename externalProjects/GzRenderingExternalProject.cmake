# ogre1 does not support the OGRE 14 built here; gz-sim defaults to ogre2 anyway.
robot_farm_add_project(GzRenderingExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-rendering/archive/refs/tags/gz-rendering10_10.0.2.tar.gz"
  DEPENDS
    GzCmakeExternalProject
    GzCommonExternalProject
    GzMathExternalProject
    GzPluginExternalProject
    GzUtilsExternalProject
    OgreNextExternalProject
  CMAKE_ARGS
    -DSKIP_ogre:BOOL=ON
    -DSKIP_optix:BOOL=ON)
