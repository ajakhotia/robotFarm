robot_farm_add_project(Eigen3ExternalProject
  URL "https://gitlab.com/libeigen/eigen/-/archive/5.0.1/eigen-5.0.1.tar.gz"
  DEPENDS
    BoostExternalProject
    SuiteSparseExternalProject)
