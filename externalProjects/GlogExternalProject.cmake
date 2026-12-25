robot_farm_add_project(GlogExternalProject
  URL "https://github.com/google/glog/archive/refs/tags/v0.7.1.tar.gz"
  URL_HASH SHA256=00e4a87e87b7e7612f519a41e491f16623b12423620006f59f5688bfd8d13b08
  DEPENDS
    GFlagsExternalProject
    GoogleTestExternalProject)
