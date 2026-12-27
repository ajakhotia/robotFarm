cmake_minimum_required(VERSION 3.27)
project(exampleProject VERSION 0.1.0 LANGUAGES CXX)

if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "" FORCE)
endif()

# Installed files find robotFarm's libraries where they were linked, without LD_LIBRARY_PATH.
set(CMAKE_INSTALL_RPATH_USE_LINK_PATH ON)

add_subdirectory(src/example_project/engine)
