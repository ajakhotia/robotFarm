# Built here rather than taken from the distribution, so gz-common and Open3D share one Assimp on
# every release; Open3D needs Assimp 6, which Ubuntu 24.04 lacks.
robot_farm_add_project(AssimpExternalProject
  URL "https://github.com/assimp/assimp/archive/refs/tags/v6.0.4.tar.gz"
  URL_HASH SHA256=afa5487efdd285661afa842c85187cd8c541edad92e8d4aa85be4fca7476eccc
  CMAKE_ARGS
    -DASSIMP_BUILD_TESTS:BOOL=OFF
    -DASSIMP_WARNINGS_AS_ERRORS:BOOL=OFF)
