#[[ NVIDIA ships TensorRT only as prebuilt binaries. 11.5 is the release Torch-TensorRT 2.16 builds
    against; on arm64 it is 11.5.1, the one that supports Jetson and has no x86-64 archive. The
    archive installs under lib/TensorRT-Enterprise, where find_package finds its CMake package; that
    package checks every library it lists, the builder resources for Windows targets included. Its
    Python binding is adopted as the tensorrt wheel, linked there. ]]
set(TENSORRT_ARCHIVE_x86_64 11.5.0.63 ebeaadd0e259e461c2c39d21ca8232f6a575241006eb0d93050e38d6b324d7bc)
set(TENSORRT_ARCHIVE_aarch64 11.5.1.12 43d761c41d504f53c4b6d4138034cc4af78bc8cde402d95010fd56b0885aa305)
list(GET TENSORRT_ARCHIVE_${CMAKE_SYSTEM_PROCESSOR} 0 TENSORRT_VERSION)
list(GET TENSORRT_ARCHIVE_${CMAKE_SYSTEM_PROCESSOR} 1 TENSORRT_ARCHIVE_HASH)
string(REGEX MATCH "^[0-9]+\.[0-9]+\.[0-9]+" TENSORRT_RELEASE ${TENSORRT_VERSION})
set(TENSORRT_HOME ${CMAKE_INSTALL_PREFIX}/lib/TensorRT-Enterprise)

robot_farm_add_project(TensorRTExternalProject
  WHEEL
  URL "https://developer.download.nvidia.com/compute/machine-learning/tensorrt/${TENSORRT_RELEASE}/tars/TensorRT-Enterprise-${TENSORRT_VERSION}-Linux-${CMAKE_SYSTEM_PROCESSOR}-cuda-13.5-Release-external.tar.zst"
  URL_HASH SHA256=${TENSORRT_ARCHIVE_HASH}
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ${ROBOT_FARM_ADOPT}
    --name tensorrt
    --version ${TENSORRT_VERSION}+${ROBOT_FARM_WHEEL_LABEL}
    --rpath ${TENSORRT_HOME}/lib
    <SOURCE_DIR>/python
  INSTALL_COMMAND ${CMAKE_COMMAND} -E copy_directory <SOURCE_DIR> ${TENSORRT_HOME}
    COMMAND ${CMAKE_COMMAND} -E rm -rf ${TENSORRT_HOME}/python)
