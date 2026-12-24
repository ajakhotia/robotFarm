set(VTK_VERSION 9.6.2)

# The patch, taken from VTK's master branch, reads GDAL 3.13's metadata, which is now const.
robot_farm_add_project(VTKExternalProject
  WHEEL
  URL "https://github.com/Kitware/VTK/archive/refs/tags/v${VTK_VERSION}.tar.gz"
  PATCH vtk.patch
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name vtk
      --version ${VTK_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --prefix ${CMAKE_INSTALL_PREFIX}
      --rpath ${CMAKE_INSTALL_PREFIX}/lib
      vtkmodules vtk.py
  DEPENDS
    BoostExternalProject
    FmtExternalProject
    GdalExternalProject
  CMAKE_ARGS
    # The bundled ioss takes fmt::format from fmt/core.h, which since fmt 12.2 needs this define.
    -DCMAKE_CXX_FLAGS:STRING=-DFMT_DEPRECATED_HEAVY_CORE
    # The bundled hdf5 misdetects vasprintf.
    -DH5_HAVE_VASPRINTF:BOOL=OFF
    -DVTK_GROUP_ENABLE_Qt:STRING=WANT
    -DVTK_MODULE_ENABLE_VTK_GeovisGDAL:STRING=YES
    -DVTK_MODULE_ENABLE_VTK_InfovisBoost:STRING=YES
    -DVTK_MODULE_ENABLE_VTK_InfovisBoostGraphAlgorithms:STRING=YES
    -DVTK_MODULE_ENABLE_VTK_IOFFMPEG:STRING=YES
    -DVTK_MODULE_ENABLE_VTK_IOGDAL:STRING=YES
    -DVTK_MODULE_USE_EXTERNAL_VTK_fmt:BOOL=ON
    -DVTK_SMP_ENABLE_TBB:BOOL=ON
    -DVTK_SMP_IMPLEMENTATION_TYPE:STRING=TBB
    -DVTK_USE_MPI:BOOL=ON
    -DVTK_WRAP_PYTHON:BOOL=ON)
