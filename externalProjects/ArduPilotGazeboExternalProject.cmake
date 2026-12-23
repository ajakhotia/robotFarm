# Upstream has no tags; pinned to a main commit with Gazebo Jetty support.
robot_farm_add_project(ArduPilotGazeboExternalProject
  SHARED_ONLY
  URL "https://github.com/ArduPilot/ardupilot_gazebo/archive/f116b03552d05c8d0b0bed5ed67033a1183121d1.tar.gz"
  # Upstream picks the Gazebo release from the environment.
  CMAKE_COMMAND ${CMAKE_COMMAND} -E env GZ_VERSION=jetty ${CMAKE_COMMAND}
  DEPENDS
    GzCmakeExternalProject
    GzCommonExternalProject
    GzRenderingExternalProject
    GzSimExternalProject
    OpenCVExternalProject
    RapidJSONExternalProject)
