#[[ Local mirrors of CI: per Ubuntu version, a target that builds the base image and one that
    compiles robotFarm inside it with the gnu-shared preset. The source is bind-mounted read-only
    and ccache persists in a docker volume per Ubuntu version. ]]
foreach(ROBOT_FARM_UBUNTU_VERSION 24.04 26.04)
  string(REPLACE "." "" ROBOT_FARM_UBUNTU_ID ${ROBOT_FARM_UBUNTU_VERSION})
  string(REPLACE "." "-" ROBOT_FARM_UBUNTU_SLUG ubuntu-${ROBOT_FARM_UBUNTU_VERSION})
  set(ROBOT_FARM_IMAGE robotfarm/${ROBOT_FARM_UBUNTU_SLUG}/base:latest)

  add_custom_target(dockerUbuntu${ROBOT_FARM_UBUNTU_ID}Image
    COMMAND docker buildx build --progress=plain
      --target base
      --tag ${ROBOT_FARM_IMAGE}
      --build-arg OS_BASE=ghcr.io/ajakhotia/infracommons/weekly-base/${ROBOT_FARM_UBUNTU_SLUG}:latest
      --file ${CMAKE_CURRENT_LIST_DIR}/ubuntu.dockerfile
      ${robotFarm_SOURCE_DIR}
    WORKING_DIRECTORY ${robotFarm_SOURCE_DIR}
    COMMENT "Building the robotFarm base image for ubuntu ${ROBOT_FARM_UBUNTU_VERSION}"
    VERBATIM
    USES_TERMINAL)

  add_custom_target(dockerUbuntu${ROBOT_FARM_UBUNTU_ID}Build
    COMMAND docker run --rm
      --volume ${robotFarm_SOURCE_DIR}:/tmp/robotFarm-src:ro
      --volume robotfarm-ccache-${ROBOT_FARM_UBUNTU_SLUG}:/var/cache/ccache
      --volume robotfarm-cargo-${ROBOT_FARM_UBUNTU_SLUG}:/var/cache/cargo
      --env CCACHE_DIR=/var/cache/ccache
      --env CCACHE_MAXSIZE=20G
      --env CMAKE_C_COMPILER_LAUNCHER=ccache
      --env CMAKE_CXX_COMPILER_LAUNCHER=ccache
      --env CMAKE_CUDA_COMPILER_LAUNCHER=ccache
      --env CARGO_HOME=/var/cache/cargo/home
      ${ROBOT_FARM_IMAGE}
      bash -c "set -euo pipefail &&
        cmake -S /tmp/robotFarm-src -B /tmp/robotFarm-build --preset gnu-shared &&
        cmake --build /tmp/robotFarm-build &&
        cmake --install /tmp/robotFarm-build &&
        ccache --show-stats"
    WORKING_DIRECTORY ${robotFarm_SOURCE_DIR}
    COMMENT "Compiling robotFarm in ${ROBOT_FARM_IMAGE}"
    VERBATIM
    USES_TERMINAL)

  add_dependencies(dockerUbuntu${ROBOT_FARM_UBUNTU_ID}Build dockerUbuntu${ROBOT_FARM_UBUNTU_ID}Image)
endforeach()
