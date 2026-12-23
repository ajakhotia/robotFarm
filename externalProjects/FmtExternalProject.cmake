# The one fmt of the prefix: spdlog, DART, Open3D and VTK all format through it. PyTorch cannot be
# pointed at it and compiles in its own.
robot_farm_add_project(FmtExternalProject
  URL "https://github.com/fmtlib/fmt/archive/refs/tags/12.2.1.tar.gz"
  CMAKE_ARGS
    -DFMT_DOC:BOOL=OFF
    -DFMT_TEST:BOOL=OFF)
