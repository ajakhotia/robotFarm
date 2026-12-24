robot_farm_add_project(OatppExternalProject
  URL "https://github.com/oatpp/oatpp/archive/refs/tags/1.3.1.tar.gz"
  URL_HASH SHA256=9dd31f005ab0b3e8895a478d750d7dbce99e42750a147a3c42a9daecbddedd64
  CMAKE_ARGS
    # Ignores BUILD_TESTING.
    -DOATPP_BUILD_TESTS:BOOL=OFF)
