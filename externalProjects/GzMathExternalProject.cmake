set(GZ_MATH_VERSION 9.2.0)

robot_farm_add_project(GzMathExternalProject
  WHEEL
  URL "https://github.com/gazebosim/gz-math/archive/refs/tags/gz-math9_${GZ_MATH_VERSION}.tar.gz"
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name gz-math9
      --version ${GZ_MATH_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --requires numpy
      --root ${CMAKE_INSTALL_PREFIX}/lib/python
      gz/math*
  DEPENDS
    Eigen3ExternalProject
    GzCmakeExternalProject
    GzUtilsExternalProject)
