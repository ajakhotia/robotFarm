# Only dartpy's viewer needs it. Ubuntu's build pulls in the distribution's GDAL and Boost, so this
# one keeps to the image and font plugins the viewer uses.
robot_farm_add_project(OpenSceneGraphExternalProject
  SHARED_ONLY
  URL "https://github.com/openscenegraph/OpenSceneGraph/archive/refs/tags/OpenSceneGraph-3.6.5.tar.gz"
  URL_HASH SHA256=aea196550f02974d6d09291c5d83b51ca6a03b3767e234a8c0e21322927d1e12
  CMAKE_ARGS
    # The plugins install one directory below the libraries they load.
    "-DCMAKE_INSTALL_RPATH:STRING=\$ORIGIN${ROBOT_FARM_LIST_SEPARATOR}\$ORIGIN/.."
    # Upstream installs into lib64 otherwise.
    -DLIB_POSTFIX:STRING=
    -DBUILD_OSG_APPLICATIONS:BOOL=OFF
    -DBUILD_OSG_PLUGINS_BY_DEFAULT:BOOL=OFF
    -DBUILD_OSG_PLUGIN_FREETYPE:BOOL=ON
    -DBUILD_OSG_PLUGIN_JPEG:BOOL=ON
    -DBUILD_OSG_PLUGIN_PNG:BOOL=ON)
