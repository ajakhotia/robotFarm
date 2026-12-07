#[[ Python bindings build with the interpreter of one throwaway venv in the build tree, which
    holds the build tooling (cmake/pythonBuildRequirements.txt) and every wheel built so far.
    Each wheel is published to the wheelhouse, a flat directory that pip (--find-links) and uv
    (a flat index) install from. Wheels carry the PyPI name downstream packages depend on and
    the upstream version with the local label +robotfarm. ]]
set(ROBOT_FARM_PYTHON_VENV ${CMAKE_BINARY_DIR}/PythonBuildVenv/venv)
set(ROBOT_FARM_PYTHON ${ROBOT_FARM_PYTHON_VENV}/bin/python)
set(ROBOT_FARM_WHEELHOUSE ${CMAKE_INSTALL_PREFIX}/share/robotFarm/wheels)
set(ROBOT_FARM_WHEEL_LABEL robotfarm)
set(ROBOT_FARM_WHEELHOUSE_TOOL ${CMAKE_CURRENT_LIST_DIR}/wheelhouse.py)

# CMAKE_CUDA_ARCHITECTURES as PyTorch and its extensions read TORCH_CUDA_ARCH_LIST ("7.5 9.0+PTX"),
# with CMake's special values (all, all-major, native) resolved; a bare architecture embeds PTX.
set(ROBOT_FARM_TORCH_CUDA_ARCH_LIST ${CMAKE_CUDA_ARCHITECTURES})
if(ROBOT_FARM_TORCH_CUDA_ARCH_LIST MATCHES "^(all|all-major|native)$")
  string(TOUPPER "${ROBOT_FARM_TORCH_CUDA_ARCH_LIST}" ROBOT_FARM_CUDA_SPECIAL_VALUE)
  string(REPLACE "-" "_" ROBOT_FARM_CUDA_SPECIAL_VALUE "${ROBOT_FARM_CUDA_SPECIAL_VALUE}")
  set(ROBOT_FARM_TORCH_CUDA_ARCH_LIST ${CMAKE_CUDA_ARCHITECTURES_${ROBOT_FARM_CUDA_SPECIAL_VALUE}})
endif()
list(TRANSFORM ROBOT_FARM_TORCH_CUDA_ARCH_LIST REPLACE "^([0-9]+)([0-9])([a-z]?)-real$" "\\1.\\2\\3")
list(TRANSFORM ROBOT_FARM_TORCH_CUDA_ARCH_LIST REPLACE "^([0-9]+)([0-9])([a-z]?)(-virtual)?$" "\\1.\\2\\3+PTX")
list(JOIN ROBOT_FARM_TORCH_CUDA_ARCH_LIST " " ROBOT_FARM_TORCH_CUDA_ARCH_LIST)
