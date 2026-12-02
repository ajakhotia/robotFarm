robot_farm_add_project(ZenohCppExternalProject
  URL "https://github.com/eclipse-zenoh/zenoh-cpp/archive/refs/tags/1.10.0.tar.gz"
  DEPENDS
    ZenohCExternalProject
  CMAKE_ARGS
    -DZENOHCXX_ZENOHC:BOOL=ON
    -DZENOHCXX_ZENOHPICO:BOOL=OFF
    -DZENOHCXX_ENABLE_TESTS:BOOL=OFF
    -DZENOHCXX_ENABLE_EXAMPLES:BOOL=OFF)
