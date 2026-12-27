# libavif's Python binding. PyPI's wheel bundles a libavif of its own, a second copy beside
# robotFarm's. Raqm and FriBiDi are compiled in, as they are there.
set(PILLOW_VERSION 13.0.0)

robot_farm_add_project(PillowExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://files.pythonhosted.org/packages/ce/a4/9cc30690a394a8305e8be4c9036aa16d0dfddadd09079860b582f562496d/pillow-${PILLOW_VERSION}.tar.gz"
  URL_HASH SHA256=cdcd1ba258178f7356d74170c9a81ba4eab6a5d55748bc402a5a2a6fe6be3510
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      --modify CPATH=path_list_prepend:${CMAKE_INSTALL_PREFIX}/include
      --modify LIBRARY_PATH=path_list_prepend:${CMAKE_INSTALL_PREFIX}/lib
    ${ROBOT_FARM_BUILD_WHEEL}
      -Cavif=enable
      -Cfreetype=enable
      -Cfribidi=vendor
      -Cjpeg2000=enable
      -Clcms=enable
      -Craqm=vendor
      -Ctiff=enable
      -Cwebp=enable
      -Cxcb=enable
      <SOURCE_DIR>
  INSTALL_COMMAND ${ROBOT_FARM_ADOPT}
    --name pillow
    --version ${PILLOW_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    --rpath ${CMAKE_INSTALL_PREFIX}/lib
    <BINARY_DIR>/upstream
  DEPENDS
    LibavifExternalProject
    Pybind11ExternalProject)
