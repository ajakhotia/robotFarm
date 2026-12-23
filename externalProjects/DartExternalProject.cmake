# Gazebo's default physics engine, built here so it shares robotFarm's Eigen with gz-physics, which
# passes Eigen types to it.
set(DART_VERSION 6.20.6)

robot_farm_add_project(DartExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://github.com/dartsim/dart/archive/refs/tags/v${DART_VERSION}.tar.gz"
  # dartpy is not part of the default target, yet the install expects it.
  BUILD_COMMAND ${CMAKE_COMMAND} --build <BINARY_DIR> --target all dartpy
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name dartpy
      --version ${DART_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --requires numpy
      --root <BINARY_DIR>/python/dartpy
      --rpath ${CMAKE_INSTALL_PREFIX}/lib
      dartpy*.so
  DEPENDS
    AssimpExternalProject
    Eigen3ExternalProject
    FclExternalProject
    OpenSceneGraphExternalProject
  CMAKE_ARGS
    # The wheel packs dartpy from the build tree, whose libraries it would otherwise load.
    -DCMAKE_BUILD_WITH_INSTALL_RPATH:BOOL=ON
    -DDART_BUILD_DARTPY:BOOL=ON
    -DDART_BUILD_EXAMPLES:BOOL=OFF
    -DDART_BUILD_TUTORIALS:BOOL=OFF
    # DART compiles spdlog in against the system's fmt; beside robotFarm's spdlog, which carries
    # its own fmt, the first message logged crashes.
    -DDART_SKIP_spdlog:BOOL=ON
    -DDART_TREAT_WARNINGS_AS_ERRORS:BOOL=OFF
    -DDART_USE_SYSTEM_PYBIND11:BOOL=ON)
