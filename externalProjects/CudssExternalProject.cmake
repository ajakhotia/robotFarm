#[[ NVIDIA ships cuDSS only as prebuilt binaries. The patch lets two directories load its config.
    CUDA 13 has one arm64 toolkit, sbsa, for servers and Jetson alike; the aarch64 (Tegra)
    archives stop at CUDA 12. ]]
set(CUDSS_ARCHIVE_x86_64 linux-x86_64 0a155540d7b90d42105d38886fa630f1ec91d7b05580a28bd1fa04fa16e19ffe)
set(CUDSS_ARCHIVE_aarch64 linux-sbsa bd40403a984ab25ad7ac96d54d14863645256c7dca449fdf9836309d7b80e308)
list(GET CUDSS_ARCHIVE_${CMAKE_SYSTEM_PROCESSOR} 0 CUDSS_PLATFORM)
list(GET CUDSS_ARCHIVE_${CMAKE_SYSTEM_PROCESSOR} 1 CUDSS_ARCHIVE_HASH)

robot_farm_add_project(CudssExternalProject
  URL "https://developer.download.nvidia.com/compute/cudss/redist/libcudss/${CUDSS_PLATFORM}/libcudss-${CUDSS_PLATFORM}-1.0.0.35_cuda13-archive.tar.xz"
  PATCH cudss.patch
  URL_HASH SHA256=${CUDSS_ARCHIVE_HASH}
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ""
  INSTALL_COMMAND ${CMAKE_COMMAND} -E copy_directory <SOURCE_DIR>/include ${CMAKE_INSTALL_PREFIX}/include
    COMMAND ${CMAKE_COMMAND} -E copy_directory <SOURCE_DIR>/lib ${CMAKE_INSTALL_PREFIX}/lib
    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_INSTALL_PREFIX}/share/licenses/cudss
    COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/LICENSE ${CMAKE_INSTALL_PREFIX}/share/licenses/cudss/LICENSE)
