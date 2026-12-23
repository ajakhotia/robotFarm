# The osgeo package; it finds robotFarm's GDAL through the gdal-config on PATH and must match its
# version.
include(${ROBOT_FARM_PROJECT_DIR}/GdalExternalProject.cmake)

robot_farm_add_project(GdalPythonExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://files.pythonhosted.org/packages/09/69/7df9f58028131bd43608fa0748bf9a55911fba7746f92c933c96a31b3ecb/gdal-${GDAL_VERSION}.tar.gz"
  URL_HASH SHA256=8c83bc875ce086223748c30eb89b575742566551f474abde36eacf1b748355f4
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      --modify PATH=path_list_prepend:${CMAKE_INSTALL_PREFIX}/bin
    ${ROBOT_FARM_BUILD_WHEEL} <SOURCE_DIR>
  INSTALL_COMMAND ${ROBOT_FARM_ADOPT}
    --name GDAL
    --version ${GDAL_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    --rpath ${CMAKE_INSTALL_PREFIX}/lib
    <BINARY_DIR>/upstream
  DEPENDS
    GdalExternalProject)
