set(FLATBUFFERS_VERSION 25.12.19)

# The Python runtime is pure Python, packed from the same source as flatc.
robot_farm_add_project(FlatBuffersExternalProject
  WHEEL
  URL "https://github.com/google/flatbuffers/archive/refs/tags/v${FLATBUFFERS_VERSION}.tar.gz"
  URL_HASH SHA256=f81c3162b1046fe8b84b9a0dbdd383e24fdbcf88583b9cb6028f90d04d90696a
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name flatbuffers
      --version ${FLATBUFFERS_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --pure
      --root <SOURCE_DIR>/python
      flatbuffers
  CMAKE_ARGS
    -DFLATBUFFERS_BUILD_SHAREDLIB:BOOL=${BUILD_SHARED_LIBS}
    # Unit tests fail with warnings.
    -DFLATBUFFERS_BUILD_TESTS:BOOL=OFF)
