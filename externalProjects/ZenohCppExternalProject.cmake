robot_farm_add_project(ZenohCppExternalProject
  URL "https://github.com/eclipse-zenoh/zenoh-cpp/archive/refs/tags/1.10.0.tar.gz"
  URL_HASH SHA256=c7aed678b421dcce0e3c39fa9ce5dc9bdd92180000beca1e0db9e0c6e78a4f3d
  DEPENDS
    ZenohCExternalProject
  CMAKE_ARGS
    -DZENOHCXX_ENABLE_TESTS:BOOL=OFF
    -DZENOHCXX_ENABLE_EXAMPLES:BOOL=OFF)
