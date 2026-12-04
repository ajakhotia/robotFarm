# Shared memory and the unstable API match what gz-transport expects from ROS 2's zenoh.
robot_farm_add_project(ZenohCExternalProject
  URL "https://github.com/eclipse-zenoh/zenoh-c/archive/refs/tags/1.10.0.tar.gz"
  CMAKE_ARGS
    -DZENOHC_BUILD_WITH_SHARED_MEMORY:BOOL=ON
    -DZENOHC_BUILD_WITH_UNSTABLE_API:BOOL=ON)
