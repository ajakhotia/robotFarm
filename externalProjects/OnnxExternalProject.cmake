#[[ The C++ libraries and the Python wheel, both on robotFarm's shared protobuf and Abseil, which
    PyPI's onnx compiles in and exports. The wheel loads the installed libonnx.

    protobuf aborts a program that registers one message definition twice. A stock shared build puts
    the definitions in both libonnx and libonnx_proto, and its Python module always carries another
    copy, so "import onnx" could not share a program with anything that links libonnx, PyTorch
    included. The patch leaves the definitions in libonnx_proto alone and lets the Python module link
    the shared libonnx. It also makes the two operator fixes that ONNX Runtime needs and makes in its
    own copy of ONNX: GroupNormalization 18 stays usable, and an axis is checked against its upper
    bound. ONNX Runtime registers its own operators in the shared libonnx, some under the names of
    ONNX's, so the patch has ONNX's Python reference evaluator read ONNX's operators alone. ]]
set(ONNX_VERSION 1.23.2)

robot_farm_add_project(OnnxExternalProject
  SHARED_ONLY
  WHEEL
  URL "https://files.pythonhosted.org/packages/3f/62/bc2dfadb63ecf04cb2d65a6b17751863039d36c65de51d6a3128ab35f1e7/onnx-${ONNX_VERSION}.tar.gz"
  URL_HASH SHA256=008cb0467b2bbee41448acc7da8b6f4e704624cb0d327a2d5adafc7ce19bc5b8
  PATCH onnx.patch
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${CMAKE_COMMAND} -E env
        "CMAKE_ARGS=-DBUILD_SHARED_LIBS=ON -DONNX_USE_PROTOBUF_SHARED_LIBS=ON -DCMAKE_PREFIX_PATH=${CMAKE_INSTALL_PREFIX}"
      ${ROBOT_FARM_BUILD_WHEEL} <SOURCE_DIR>
    COMMAND ${ROBOT_FARM_ADOPT}
      --name onnx
      --version ${ONNX_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
      --rpath ${CMAKE_INSTALL_PREFIX}/lib
      <BINARY_DIR>/upstream
  DEPENDS
    AbseilExternalProject
    ProtobufExternalProject
    ProtobufPythonExternalProject)
