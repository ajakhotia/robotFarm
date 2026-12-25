robot_farm_add_project(OatppWebSocketExternalProject
  URL "https://github.com/oatpp/oatpp-websocket/archive/refs/tags/1.3.0.tar.gz"
  URL_HASH SHA256=8215765238c595e296c9ea961670064ff9c44e3e0f9accda59d81b10cc29873b
  DEPENDS
    OatppExternalProject
  CMAKE_ARGS
    # Ignores BUILD_TESTING.
    -DOATPP_BUILD_TESTS:BOOL=OFF)
