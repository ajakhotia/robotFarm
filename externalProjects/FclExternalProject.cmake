# Built here because Ubuntu's FCL is compiled against Eigen 3.4 and installs it beside robotFarm's.
# Pinned past 0.7.0, whose C++11 is too old for Eigen 5. FCL requests Eigen 3, which Eigen 5's package
# rejects, and then finds the prefix's headers through its own module, reporting version "..".
robot_farm_add_project(FclExternalProject
  URL "https://github.com/flexible-collision-library/fcl/archive/be0f1b9b7ef219cecf5f5611c5a79e8577580e13.tar.gz"
  URL_HASH SHA256=8678fb4e17525c27a8364d33e0c13f59c9b6418f16df77dda1555a178f418914
  DEPENDS
    Eigen3ExternalProject
  CMAKE_ARGS
    -DFCL_STATIC_LIBRARY:BOOL=$<NOT:$<BOOL:${BUILD_SHARED_LIBS}>>)
