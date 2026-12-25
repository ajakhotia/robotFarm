# Must match the gSOAP ArduPilot vendors in modules/gsoap; move with the ArduPilot pin.
robot_farm_add_project(GsoapExternalProject
  URL "https://github.com/ArduPilot/gsoap/archive/e1f690585d4803402584962bfaa8240ecaf1db30.tar.gz"
  URL_HASH SHA256=61913180d4af8cb9a22d2764f8f7b0d22cb38823eeaf93f2f9cb80a4112c0012
  # Archive timestamps keep make from regenerating the autotools files.
  DOWNLOAD_EXTRACT_TIMESTAMP TRUE
  BUILD_IN_SOURCE ON
  CONFIGURE_COMMAND ${CMAKE_COMMAND} -E env CC=${CMAKE_C_COMPILER} CXX=${CMAKE_CXX_COMPILER}
    <SOURCE_DIR>/configure --prefix=${CMAKE_INSTALL_PREFIX} --enable-ipv6)
