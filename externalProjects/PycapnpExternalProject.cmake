# pycapnp finds robotFarm's capnp through the capnp tool on PATH and pkg-config, instead of
# bundling its own; the RPATH points the extension at it.
set(PYCAPNP_VERSION 2.2.4)

robot_farm_add_project(PycapnpExternalProject
  WHEEL
  URL "https://files.pythonhosted.org/packages/a1/b6/de6176fd9d0a16b2ca03f1f6dfea391ef64222a394dc135c2f7bac2347fa/pycapnp-${PYCAPNP_VERSION}.tar.gz"
  URL_HASH SHA256=a598bd3952de76a803a53b845c8c300828338b949946d49f8af716328cda0a1a
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      --modify PATH=path_list_prepend:${CMAKE_INSTALL_PREFIX}/bin
      --modify PKG_CONFIG_PATH=path_list_prepend:${CMAKE_INSTALL_PREFIX}/lib/pkgconfig
    ${ROBOT_FARM_BUILD_WHEEL} <SOURCE_DIR>
  INSTALL_COMMAND ${ROBOT_FARM_ADOPT}
    --name pycapnp
    --version ${PYCAPNP_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    --rpath ${CMAKE_INSTALL_PREFIX}/lib
    <BINARY_DIR>/upstream
  DEPENDS
    CapnprotoExternalProject)
