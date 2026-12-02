robot_farm_add_project(GzMsgsExternalProject
  URL "https://github.com/gazebosim/gz-msgs/archive/refs/tags/gz-msgs12_12.0.2.tar.gz"
  DEPENDS
    GzCmakeExternalProject
    GzMathExternalProject
    GzToolsExternalProject
    ProtobufExternalProject)
