#[[ Gazebo Jetty: every gz library and sdformat. gz cannot be consumed statically
    (gz-rendering fails to export terra; gz-common and gz-plugin configs name unresolvable
    targets), so its consumers are SHARED_ONLY. ]]
robot_farm_add_project(GazeboExternalProject
  DEPENDS
    GzCmakeExternalProject
    GzCommonExternalProject
    GzFuelToolsExternalProject
    GzGuiExternalProject
    GzLaunchExternalProject
    GzMathExternalProject
    GzMsgsExternalProject
    GzPhysicsExternalProject
    GzPluginExternalProject
    GzRenderingExternalProject
    GzSensorsExternalProject
    GzSimExternalProject
    GzToolsExternalProject
    GzTransportExternalProject
    GzUtilsExternalProject
    SdformatExternalProject)
