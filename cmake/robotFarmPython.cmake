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

## Resolves CMAKE_CUDA_ARCHITECTURES to the list of architectures it stands for, so projects
## that inspect the list can take CMake's special values (all, all-major, native).
##
## Usage:
##   robot_farm_cuda_architectures(OUTPUT_VARIABLE <variable> [TORCH_STYLE])
##
## @param TORCH_STYLE Spell the list the way PyTorch and its extensions read
##   TORCH_CUDA_ARCH_LIST ("7.5 8.0 12.0a") instead of as a CMake list.
function(robot_farm_cuda_architectures)
  set(OPTIONS_ARGUMENTS TORCH_STYLE)
  set(SINGLE_VALUE_ARGUMENTS OUTPUT_VARIABLE)
  set(MULTI_VALUE_ARGUMENTS "")

  cmake_parse_arguments("RFCA_PARAM"
    "${OPTIONS_ARGUMENTS}"
    "${SINGLE_VALUE_ARGUMENTS}"
    "${MULTI_VALUE_ARGUMENTS}"
    ${ARGN})

  if(NOT RFCA_PARAM_OUTPUT_VARIABLE)
    message(FATAL_ERROR "robot_farm_cuda_architectures: OUTPUT_VARIABLE is required.")
  endif()

  set(RFCA_ARCHITECTURES ${CMAKE_CUDA_ARCHITECTURES})
  if(RFCA_ARCHITECTURES MATCHES "^(all|all-major|native)$")
    string(TOUPPER "${RFCA_ARCHITECTURES}" RFCA_SPECIAL_VALUE)
    string(REPLACE "-" "_" RFCA_SPECIAL_VALUE "${RFCA_SPECIAL_VALUE}")
    set(RFCA_ARCHITECTURES ${CMAKE_CUDA_ARCHITECTURES_${RFCA_SPECIAL_VALUE}})
  endif()

  # CMake's bare architecture embeds SASS and PTX, which PyTorch spells +PTX.
  if(RFCA_PARAM_TORCH_STYLE)
    list(TRANSFORM RFCA_ARCHITECTURES REPLACE "^([0-9]+)([0-9])([a-z]?)-real$" "\\1.\\2\\3")
    list(TRANSFORM RFCA_ARCHITECTURES REPLACE "^([0-9]+)([0-9])([a-z]?)(-virtual)?$" "\\1.\\2\\3+PTX")
    list(JOIN RFCA_ARCHITECTURES " " RFCA_ARCHITECTURES)
  endif()

  set(${RFCA_PARAM_OUTPUT_VARIABLE} "${RFCA_ARCHITECTURES}" PARENT_SCOPE)
endfunction()
