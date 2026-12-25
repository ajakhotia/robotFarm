# Upstream's last release, 1.1.0, assigns to a const member, which GCC 15 rejects. The fix is only
# on master, so this pins a master commit.
robot_farm_add_project(RapidJSONExternalProject
  URL "https://github.com/Tencent/rapidjson/archive/297637bc0a0f00dc504dbc1a47ebdaa577f8ae19.tar.gz"
  URL_HASH SHA256=104f57d1512da80740a3eca7d7b2acee7f749d79dbf15328ad1869c5c962011b
  CMAKE_ARGS
    -DRAPIDJSON_BUILD_DOC:BOOL=OFF
    -DRAPIDJSON_BUILD_EXAMPLES:BOOL=OFF
    -DRAPIDJSON_BUILD_TESTS:BOOL=OFF)
