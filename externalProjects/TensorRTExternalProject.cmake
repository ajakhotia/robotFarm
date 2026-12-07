#[[ NVIDIA ships TensorRT only as prebuilt binaries. 11.4 is the release Torch-TensorRT 2.15 builds
    against. The archive installs under lib/TensorRT-Enterprise, where find_package finds its
    CMake package; that package checks every library it lists, the builder resources for Windows
    targets included. Its Python binding is adopted as the tensorrt wheel, linked there. ]]
set(TENSORRT_VERSION 11.4.0.106)
string(REGEX MATCH "^[0-9]+\.[0-9]+\.[0-9]+" TENSORRT_RELEASE ${TENSORRT_VERSION})
set(TENSORRT_ARCHIVE_HASH_x86_64 c67c87674cbe7b2337d1c30cb16d48686ab79ecb11bf08cb764b71f4f2bb711b)
set(TENSORRT_ARCHIVE_HASH_aarch64 00c1b478555df9830bdc72a950b4d8b482715e691ac3627e66b66f7b6a712077)
set(TENSORRT_HOME ${CMAKE_INSTALL_PREFIX}/lib/TensorRT-Enterprise)

robot_farm_add_project(TensorRTExternalProject
  WHEEL
  URL "https://developer.download.nvidia.com/compute/machine-learning/tensorrt/${TENSORRT_RELEASE}/tars/TensorRT-Enterprise-${TENSORRT_VERSION}-Linux-${CMAKE_SYSTEM_PROCESSOR}-cuda-13.4-Release-external.tar.zst"
  URL_HASH SHA256=${TENSORRT_ARCHIVE_HASH_${CMAKE_SYSTEM_PROCESSOR}}
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${ROBOT_FARM_PYTHON} ${ROBOT_FARM_WHEELHOUSE_TOOL} adopt
    --name tensorrt
    --version ${TENSORRT_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    --rpath ${TENSORRT_HOME}/lib
    --outdir <BINARY_DIR>/dist
    <SOURCE_DIR>/python
  INSTALL_COMMAND ${CMAKE_COMMAND} -E copy_directory <SOURCE_DIR> ${TENSORRT_HOME}
    COMMAND ${CMAKE_COMMAND} -E rm -rf ${TENSORRT_HOME}/python)
