# ogre1 does not support the OGRE 14 built here; gz-sim defaults to ogre2 anyway.
robot_farm_add_project(GzRenderingExternalProject
  SHARED_ONLY
  URL "https://github.com/gazebosim/gz-rendering/archive/refs/tags/gz-rendering10_10.0.2.tar.gz"
  URL_HASH SHA256=a19a773c09f96b1eab80b336cc39ec09a49107a3c355f13b867b68863378702c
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
