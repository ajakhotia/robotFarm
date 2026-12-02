# waf links SFML without its dependencies, so static builds drop the SFML-based features.
set(ARDUPILOT_SFML_OPTIONS "")
if(BUILD_SHARED_LIBS)
  set(ARDUPILOT_SFML_OPTIONS --enable-sfml --enable-sfml-audio --enable-sfml-joystick --sitl-osd --sitl-rgbled)
endif()

#[[ The SITL board builds every vehicle as a host simulator, with every optional feature but
    DDS (needs Micro-XRCE-DDS-Gen). waf takes its tools and flags from the environment and
    compiles from the submodules. Clang rejects gSOAP's casts under ArduPilot's
    -Werror=cast-align, which GCC never emits on x86. ]]
robot_farm_add_project(ArduPilotExternalProject
  GIT_REPOSITORY "https://github.com/ArduPilot/ardupilot.git"
  GIT_TAG "Copter-4.7.3"
  GIT_SHALLOW TRUE
  GIT_SUBMODULES_RECURSE TRUE
  BUILD_IN_SOURCE ON
  CONFIGURE_COMMAND ${CMAKE_COMMAND} -E env
      CC=${CMAKE_C_COMPILER}
      CXX=${CMAKE_CXX_COMPILER}
      SOAPCPP2=${CMAKE_INSTALL_PREFIX}/bin/soapcpp2
      "CPPFLAGS=-isystem ${CMAKE_INSTALL_PREFIX}/include"
      CXXFLAGS=-Wno-error=cast-align
      "LDFLAGS=-L${CMAKE_INSTALL_PREFIX}/lib -Wl,-rpath,$ORIGIN/../lib"
    ./waf configure
      --board sitl
      --prefix ${CMAKE_INSTALL_PREFIX}
      --enable-custom-controller
      --enable-gps-logging
      --enable-lttng
      --enable-onvif
      --enable-opendroneid
      --enable-scripting
      ${ARDUPILOT_SFML_OPTIONS}
  BUILD_COMMAND ./waf build
  INSTALL_COMMAND ./waf install
  DEPENDS
    GsoapExternalProject
    SfmlExternalProject)
