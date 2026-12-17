# Built against robotFarm's shared protobuf and Abseil, which PyPI's onnx compiles in and exports.
set(ONNX_VERSION 1.23.2)

robot_farm_add_project(OnnxExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://files.pythonhosted.org/packages/3f/62/bc2dfadb63ecf04cb2d65a6b17751863039d36c65de51d6a3128ab35f1e7/onnx-${ONNX_VERSION}.tar.gz"
  URL_HASH SHA256=008cb0467b2bbee41448acc7da8b6f4e704624cb0d327a2d5adafc7ce19bc5b8
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${CMAKE_COMMAND} -E env
      "CMAKE_ARGS=-DONNX_USE_PROTOBUF_SHARED_LIBS=ON -DCMAKE_PREFIX_PATH=${CMAKE_INSTALL_PREFIX}"
    ${ROBOT_FARM_BUILD_WHEEL} <SOURCE_DIR>
  INSTALL_COMMAND ${ROBOT_FARM_ADOPT}
    --name onnx
    --version ${ONNX_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    --rpath ${CMAKE_INSTALL_PREFIX}/lib
    <BINARY_DIR>/upstream
  DEPENDS
    AbseilExternalProject
    ProtobufExternalProject
    ProtobufPythonExternalProject)
