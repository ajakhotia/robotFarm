set(OGRE_VERSION 14.5.2)

robot_farm_add_project(OgreExternalProject
  WHEEL
  URL "https://github.com/OGRECave/ogre/archive/refs/tags/v${OGRE_VERSION}.tar.gz"
  URL_HASH SHA256=1949fe62f3e4b8043e82e4dc94f9b0ab412a5bffc9e10d3b1dddc80fe54fe1e3
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name ogre-python
      --version ${OGRE_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --requires numpy
      --prefix ${CMAKE_INSTALL_PREFIX}
      --site-directory dist-packages
      Ogre
  DEPENDS
    BoostExternalProject
  CMAKE_ARGS
    -DOGRE_BUILD_COMPONENT_OVERLAY_IMGUI:BOOL=OFF
    -DOGRE_BUILD_COMPONENT_PYTHON:BOOL=ON
    -DOGRE_BUILD_DEPENDENCIES:BOOL=OFF
    -DOGRE_BUILD_PLUGIN_GLSLANG:BOOL=ON
    -DOGRE_BUILD_RENDERSYSTEM_VULKAN:BOOL=ON)
