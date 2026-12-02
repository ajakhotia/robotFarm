# viz relies on VTK to include <iostream>, which VTK 9.6 no longer does (vcpkg's fix).
robot_farm_add_project(OpenCVContribExternalProject
  URL "https://github.com/opencv/opencv_contrib/archive/refs/tags/5.0.0.tar.gz"
  PATCH opencvContrib.patch
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ""
  INSTALL_COMMAND "")
