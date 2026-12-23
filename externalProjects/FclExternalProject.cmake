# Built here because Ubuntu's FCL is compiled against Eigen 3.4 and installs it beside robotFarm's.
# Pinned past 0.7.0, whose C++11 is too old for Eigen 5. The patch accepts Eigen 5, whose package
# rejects a request for version 3.
robot_farm_add_project(FclExternalProject
  URL "https://github.com/flexible-collision-library/fcl/archive/be0f1b9b7ef219cecf5f5611c5a79e8577580e13.tar.gz"
  PATCH fcl.patch
  DEPENDS
    Eigen3ExternalProject
  CMAKE_ARGS
    -DFCL_STATIC_LIBRARY:BOOL=$<NOT:$<BOOL:${BUILD_SHARED_LIBS}>>)
