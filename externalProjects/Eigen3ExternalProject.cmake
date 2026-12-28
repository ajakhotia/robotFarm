# The patch, merged upstream after 5.0.1, corrects 64-bit integer comparisons, which are wrong for
# values of 2^31 and more unless the compiler may use SSE4.2: max(2147483649, 1) returned 1.
robot_farm_add_project(Eigen3ExternalProject
  URL "https://gitlab.com/libeigen/eigen/-/archive/5.0.1/eigen-5.0.1.tar.gz"
  URL_HASH SHA256=e9c326dc8c05cd1e044c71f30f1b2e34a6161a3b6ecf445d56b53ff1669e3dec
  PATCH eigen3.patch)
