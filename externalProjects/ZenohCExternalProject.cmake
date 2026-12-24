# Shared memory and the unstable API match what gz-transport expects from ROS 2's zenoh.
robot_farm_add_project(ZenohCExternalProject
  URL "https://github.com/eclipse-zenoh/zenoh-c/archive/refs/tags/1.10.0.tar.gz"
  URL_HASH SHA256=c7bb6d90d6cbf1f612850e9bf00eaa27c47acd54247629c6de80b64e655607be
  CMAKE_ARGS
    -DZENOHC_BUILD_WITH_SHARED_MEMORY:BOOL=ON
    -DZENOHC_BUILD_WITH_UNSTABLE_API:BOOL=ON)
