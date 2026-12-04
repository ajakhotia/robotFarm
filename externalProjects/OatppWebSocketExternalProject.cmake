robot_farm_add_project(OatppWebSocketExternalProject
  URL "https://github.com/oatpp/oatpp-websocket/archive/refs/tags/1.3.0.tar.gz"
  DEPENDS
    OatppExternalProject
  CMAKE_ARGS
    # Ignores BUILD_TESTING.
    -DOATPP_BUILD_TESTS:BOOL=OFF)
