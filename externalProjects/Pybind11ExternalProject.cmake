# Every C++ binding of robotFarm is built with this copy. The wheel holds the same headers and the
# setup helpers that Python builds such as Pillow's import.
set(PYBIND11_VERSION 3.1.0)
robot_farm_add_project(Pybind11ExternalProject
  WHEEL
  URL "https://github.com/pybind/pybind11/archive/refs/tags/v${PYBIND11_VERSION}.tar.gz"
  URL_HASH SHA256=ef712655692a2e9bf7bb7874c022564a45f91d847ddee987e720cd9e28849665
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_BUILD_WHEEL} <SOURCE_DIR>
    COMMAND ${ROBOT_FARM_ADOPT}
      --name pybind11
      --version ${PYBIND11_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      <BINARY_DIR>/upstream
  CMAKE_ARGS
    # Ignores BUILD_TESTING.
    -DPYBIND11_TEST:BOOL=OFF)
