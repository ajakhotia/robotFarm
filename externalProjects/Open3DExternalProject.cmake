#[[ Open3D's C++ library installs into the prefix, and its wheel loads that copy: the bundled
    libOpen3D is dropped and the prefix added to the RPATH. Dependencies come from robotFarm and
    the system wherever their versions allow, so none is compiled in a second time. The GUI is
    off: it builds on Filament's prebuilt binaries. The patch exports the system TBB target,
    which Open3D's public headers need, includes the thrust header CUDA 13 no longer pulls in, and
    keeps warnings fatal only in Open3D's developer builds, as newer compilers and dependencies
    warn where its release did not. ]]
set(OPEN3D_VERSION 0.20.0)

robot_farm_add_project(Open3DExternalProject
  SHARED_ONLY
  HEAVY
  WHEEL
  URL "https://github.com/isl-org/Open3D/archive/refs/tags/v${OPEN3D_VERSION}.tar.gz"
  URL_HASH SHA256=66a8ff94cf3f641d77a2b885ef7bdc8e7a4e6c0fa689458d559d3f6d771feef4
  PATCH open3d.patch
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${CMAKE_COMMAND} --build <BINARY_DIR> --target pip-package
    COMMAND ${ROBOT_FARM_ADOPT}
      --name open3d
      --version ${OPEN3D_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --exclude libOpen3D.so*
      --rpath ${CMAKE_INSTALL_PREFIX}/lib
      <BINARY_DIR>/lib/python_package/pip_package
  DEPENDS
    AssimpExternalProject
    Eigen3ExternalProject
    FmtExternalProject
    MsgpackCxxExternalProject
    Pybind11ExternalProject
    VTKExternalProject
  CMAKE_ARGS
    -DBUILD_CUDA_MODULE:BOOL=ON
    -DBUILD_EXAMPLES:BOOL=OFF
    -DBUILD_GUI:BOOL=OFF
    -DDEVELOPER_BUILD:BOOL=OFF
    -DUSE_SYSTEM_ASSIMP:BOOL=ON
    -DUSE_SYSTEM_BLAS:BOOL=ON
    -DUSE_SYSTEM_CURL:BOOL=ON
    -DUSE_SYSTEM_EIGEN3:BOOL=ON
    -DUSE_SYSTEM_FMT:BOOL=ON
    -DUSE_SYSTEM_JPEG:BOOL=ON
    -DUSE_SYSTEM_JSONCPP:BOOL=ON
    -DUSE_SYSTEM_LIBLZF:BOOL=ON
    -DUSE_SYSTEM_MSGPACK:BOOL=ON
    -DUSE_SYSTEM_NANOFLANN:BOOL=ON
    -DUSE_SYSTEM_OPENSSL:BOOL=ON
    -DUSE_SYSTEM_PNG:BOOL=ON
    -DUSE_SYSTEM_PYBIND11:BOOL=ON
    -DUSE_SYSTEM_QHULLCPP:BOOL=ON
    -DUSE_SYSTEM_TBB:BOOL=ON
    -DUSE_SYSTEM_VTK:BOOL=ON
    -DUSE_SYSTEM_ZEROMQ:BOOL=ON
    -DWITH_STUBGEN:BOOL=OFF)
