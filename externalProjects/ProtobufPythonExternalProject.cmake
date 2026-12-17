#[[ Protobuf's Python runtime, the release paired with protoc's (7.x.y with protoc x.y). Its upb
    extension is self-contained, so it only has to match the version of the generated code. ]]
set(PROTOBUF_PYTHON_VERSION 7.35.1)

robot_farm_add_project(ProtobufPythonExternalProject
  WHEEL
  URL "https://files.pythonhosted.org/packages/da/01/9ef0afd7999eb9badb3a768b4aedd78c86d4c65cfaf1958ab276199e76b4/protobuf-${PROTOBUF_PYTHON_VERSION}.tar.gz"
  URL_HASH SHA256=ce115a26fe0c39a2c29973d914d327e516a6455464489fe3cd1e51a1b354f81a
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${ROBOT_FARM_BUILD_WHEEL} <SOURCE_DIR>
  INSTALL_COMMAND ${ROBOT_FARM_ADOPT}
    --name protobuf
    --version ${PROTOBUF_PYTHON_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    <BINARY_DIR>/upstream
  DEPENDS
    ProtobufExternalProject)
