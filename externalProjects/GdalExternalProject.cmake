# Without libkml, which pulls in the distribution's Boost; GDAL's own KML driver remains. The
# bindings come from GdalPythonExternalProject.
set(GDAL_VERSION 3.13.4)

robot_farm_add_project(GdalExternalProject
  URL "https://github.com/OSGeo/gdal/releases/download/v${GDAL_VERSION}/gdal-${GDAL_VERSION}.tar.gz"
  URL_HASH SHA256=5322358853bffd5d62f1123cfffb54197cfef71fb750fc5b5d549ad795f005ca
  DEPENDS
    LibavifExternalProject
  CMAKE_ARGS
    -DBUILD_CSHARP_BINDINGS:BOOL=OFF
    -DBUILD_JAVA_BINDINGS:BOOL=OFF
    -DBUILD_PYTHON_BINDINGS:BOOL=OFF
    -DGDAL_USE_LIBKML:BOOL=OFF)
