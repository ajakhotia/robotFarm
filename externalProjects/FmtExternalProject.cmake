# The one fmt of the prefix: spdlog, DART, Open3D and VTK all format through it. PyTorch cannot be
# pointed at it and compiles in its own. The patch, merged upstream after 12.2.1, lets nvcc
# compile fmt as C++17, which Open3D's CUDA code needs.
robot_farm_add_project(FmtExternalProject
  URL "https://github.com/fmtlib/fmt/archive/refs/tags/12.2.1.tar.gz"
  URL_HASH SHA256=449374d74f31b67796dece454d59b93e6f1538efcce0e9ac78000c98142c139e
  PATCH fmt.patch
  CMAKE_ARGS
    -DFMT_DOC:BOOL=OFF
    -DFMT_TEST:BOOL=OFF)
