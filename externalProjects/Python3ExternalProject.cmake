# The system Python 3 serves by default.
robot_farm_add_project(Python3ExternalProject
  SKIP_BY_DEFAULT
  URL "https://github.com/python/cpython/archive/refs/tags/v3.14.7.tar.gz"
  URL_HASH SHA256=23794c71dc5aa636ef2f6774270c3d48f755afaaa474fd3e0d49de8292b69dbb
  CONFIGURE_COMMAND <SOURCE_DIR>/configure
    --prefix=${CMAKE_INSTALL_PREFIX}
    --enable-shared
    --enable-optimizations
    --enable-loadable-sqlite-extensions
    --with-lto
    --with-system-expat)
