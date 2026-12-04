# NVIDIA ships cuDSS only as prebuilt binaries. The patch lets two directories load its config.
robot_farm_add_project(CudssExternalProject
  URL "https://developer.download.nvidia.com/compute/cudss/redist/libcudss/linux-x86_64/libcudss-linux-x86_64-1.0.0.35_cuda13-archive.tar.xz"
  PATCH cudss.patch
  URL_HASH SHA256=0a155540d7b90d42105d38886fa630f1ec91d7b05580a28bd1fa04fa16e19ffe
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ""
  INSTALL_COMMAND ${CMAKE_COMMAND} -E copy_directory <SOURCE_DIR>/include ${CMAKE_INSTALL_PREFIX}/include
    COMMAND ${CMAKE_COMMAND} -E copy_directory <SOURCE_DIR>/lib ${CMAKE_INSTALL_PREFIX}/lib
    COMMAND ${CMAKE_COMMAND} -E make_directory ${CMAKE_INSTALL_PREFIX}/share/licenses/cudss
    COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/LICENSE ${CMAKE_INSTALL_PREFIX}/share/licenses/cudss/LICENSE)
