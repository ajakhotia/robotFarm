# The system Python 3 serves by default.
robot_farm_add_project(Python3ExternalProject
  SKIP_BY_DEFAULT
  URL "https://github.com/python/cpython/archive/refs/tags/v3.14.7.tar.gz"
  CONFIGURE_COMMAND <SOURCE_DIR>/configure
    --prefix=${CMAKE_INSTALL_PREFIX}
    --enable-shared
    --enable-optimizations
    --enable-loadable-sqlite-extensions
    --with-lto
    --with-system-expat)
