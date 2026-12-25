# Upstream has no tags; pinned to a main commit with Gazebo Jetty support.
robot_farm_add_project(ArduPilotGazeboExternalProject
  SHARED_ONLY
  URL "https://github.com/ArduPilot/ardupilot_gazebo/archive/f116b03552d05c8d0b0bed5ed67033a1183121d1.tar.gz"
  URL_HASH SHA256=0f6db0f476248f64ecdc39ae9da602cf4d98511cc18bab4c829460a95aa2e94e
  # Upstream picks the Gazebo release from the environment.
  CMAKE_COMMAND ${CMAKE_COMMAND} -E env GZ_VERSION=jetty ${CMAKE_COMMAND}
  DEPENDS
    GzCmakeExternalProject
    GzCommonExternalProject
    GzRenderingExternalProject
    GzSimExternalProject
    OpenCVExternalProject
    RapidJSONExternalProject)
