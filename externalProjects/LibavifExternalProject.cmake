# Encodes and decodes through libaom, with dav1d as the faster decoder. Ubuntu's build adds
# libgav1, which loads the distribution's Abseil.
robot_farm_add_project(LibavifExternalProject
  URL "https://github.com/AOMediaCodec/libavif/archive/refs/tags/v1.4.2.tar.gz"
  URL_HASH SHA256=2b645287340ba5a631d268b551dc2d72bd73ac33335962dd36dcdb6d8366921d
  CMAKE_ARGS
    -DAVIF_CODEC_AOM:STRING=SYSTEM
    -DAVIF_CODEC_DAV1D:STRING=SYSTEM)
