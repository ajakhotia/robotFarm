robot_farm_add_project(GzPluginExternalProject
  URL "https://github.com/gazebosim/gz-plugin/archive/refs/tags/gz-plugin4_4.0.0.tar.gz"
  URL_HASH SHA256=97810f74a8dd3af867ccc3ba3a76853d81167606582dd4f0935284e9979a6209
  DEPENDS
    GzCmakeExternalProject
    GzToolsExternalProject
    GzUtilsExternalProject)
