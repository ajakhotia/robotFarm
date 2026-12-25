# Header-only. Without Boost, which Ubuntu's package pulls in and only optional adaptors use.
robot_farm_add_project(MsgpackCxxExternalProject
  URL "https://github.com/msgpack/msgpack-c/archive/refs/tags/cpp-9.0.0.tar.gz"
  URL_HASH SHA256=a72ff7471eb8adf8470a21aec33d70f184a20e215f167e2d4c38d56d9a377205
  CMAKE_ARGS
    -DMSGPACK_BUILD_DOCS:BOOL=OFF
    -DMSGPACK_CXX17:BOOL=ON
    -DMSGPACK_USE_BOOST:BOOL=OFF)
