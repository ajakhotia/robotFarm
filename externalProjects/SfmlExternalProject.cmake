# SFML 2: ArduPilot uses its API, and Ubuntu 26.04 ships only SFML 3.
robot_farm_add_project(SfmlExternalProject
  URL "https://github.com/SFML/SFML/archive/refs/tags/2.6.2.tar.gz"
  URL_HASH SHA256=15ff4d608a018f287c6a885db0a2da86ea389e516d2323629e4d4407a7ce047f)
