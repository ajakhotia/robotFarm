find_package(OpenMP REQUIRED)
find_package(CUDAToolkit)

# A CUDA SuiteSparse puts CUDA headers in cholmod.h, so every Ceres compile needs them.
list(TRANSFORM CUDAToolkit_INCLUDE_DIRS PREPEND "-isystem " OUTPUT_VARIABLE CERES_CUDA_INCLUDE_FLAGS)
list(JOIN CERES_CUDA_INCLUDE_FLAGS " " CERES_CUDA_INCLUDE_FLAGS)

#[[ Ceres publishes no release with current Abseil and CUDA support, so this pins a master
    commit. The patch, proposed upstream, honours a supplied CMAKE_CUDA_ARCHITECTURES and
    spells out the static companion's dependencies, which newer CMake rejects as recursive. ]]
robot_farm_add_project(CeresSolverExternalProject
  URL "https://github.com/ceres-solver/ceres-solver/archive/5858496d4c74c11df354736fc9493f6fe007f276.tar.gz"
  URL_HASH SHA256=35d828a3b1486afdd54db6e0463f30d35d08653523d3543200bf8febb454a1da
  PATCH ceresSolver.patch
  DEPENDS
    AbseilExternalProject
    CudssExternalProject
    Eigen3ExternalProject
    GFlagsExternalProject
    GlogExternalProject
    SuiteSparseExternalProject
  CMAKE_ARGS
    # Off by default, which drops the sparse solvers.
    -DWITH_SUITESPARSE:BOOL=ON
    # Never installed, and the benchmarks crash compilers under arm64 emulation.
    -DBUILD_BENCHMARKS:BOOL=OFF
    -DBUILD_EXAMPLES:BOOL=OFF
    -DBUILD_TESTING:BOOL=OFF
    "-DCMAKE_C_FLAGS:STRING=${OpenMP_C_FLAGS} ${CMAKE_C_FLAGS} ${CERES_CUDA_INCLUDE_FLAGS}"
    "-DCMAKE_CXX_FLAGS:STRING=${OpenMP_CXX_FLAGS} ${CMAKE_CXX_FLAGS} ${CERES_CUDA_INCLUDE_FLAGS}")
