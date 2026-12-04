robot_farm_add_project(OatppExternalProject
  URL "https://github.com/oatpp/oatpp/archive/refs/tags/1.3.1.tar.gz"
  CMAKE_ARGS
    # Ignores BUILD_TESTING.
    -DOATPP_BUILD_TESTS:BOOL=OFF)
