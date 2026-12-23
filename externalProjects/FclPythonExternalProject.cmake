# The patch raises the extension's C++11 to the C++17 that robotFarm's Eigen needs.
set(FCL_PYTHON_VERSION 0.7.0.11)

robot_farm_add_project(FclPythonExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/BerkeleyAutomation/python-fcl/archive/refs/tags/v${FCL_PYTHON_VERSION}.tar.gz"
  PATCH pythonFcl.patch
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      --modify CPATH=path_list_prepend:${CMAKE_INSTALL_PREFIX}/include/eigen3
      --modify CPATH=path_list_prepend:${CMAKE_INSTALL_PREFIX}/include
      --modify LIBRARY_PATH=path_list_prepend:${CMAKE_INSTALL_PREFIX}/lib
    ${ROBOT_FARM_BUILD_WHEEL} <SOURCE_DIR>
  INSTALL_COMMAND ${ROBOT_FARM_ADOPT}
    --name python-fcl
    --version ${FCL_PYTHON_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    --rpath ${CMAKE_INSTALL_PREFIX}/lib
    <BINARY_DIR>/upstream
  DEPENDS
    FclExternalProject)
