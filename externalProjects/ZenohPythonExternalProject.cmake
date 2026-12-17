# zenoh-python links its own Rust zenoh statically; the release matches zenoh-c's protocol.
set(ZENOH_PYTHON_VERSION 1.10.0)

robot_farm_add_project(ZenohPythonExternalProject
  WHEEL
  URL "https://files.pythonhosted.org/packages/4e/a5/c8defd28227a73bac8e7daf6de6274bbd7f22014f86fdd5e5c43c78bbd79/eclipse_zenoh-${ZENOH_PYTHON_VERSION}.tar.gz"
  URL_HASH SHA256=6904906783b7eb7ce8d5dbbb930b2e62c0ef93490b0e3dbf79e36fe4fd9727d6
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${ROBOT_FARM_BUILD_WHEEL} <SOURCE_DIR>
  INSTALL_COMMAND ${ROBOT_FARM_ADOPT}
    --name eclipse-zenoh
    --version ${ZENOH_PYTHON_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    <BINARY_DIR>/upstream
  DEPENDS
    ZenohCExternalProject)
