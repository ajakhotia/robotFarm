#[[ Python bindings build with the interpreter of one throwaway venv in the build tree, which
    holds the build tooling (the build group of pyproject.toml) and every wheel built so far.
    Each wheel is published to the wheelhouse, a flat directory that pip (--find-links) and uv
    (a flat index) install from. Wheels carry the PyPI name downstream packages depend on and
    the upstream version with the local label +robotfarm.<robotFarm's version>, so that a new release
    replaces the wheels of an older one. ]]
find_program(ROBOT_FARM_UV uv REQUIRED
  DOC "uv, which creates the build venv, builds wheels and installs them")
set(ROBOT_FARM_PYTHON_VENV ${CMAKE_BINARY_DIR}/PythonBuildVenv/venv)
set(ROBOT_FARM_PYTHON ${ROBOT_FARM_PYTHON_VENV}/bin/python)
set(ROBOT_FARM_WHEELHOUSE ${CMAKE_INSTALL_PREFIX}/share/robotFarm/wheels)
set(ROBOT_FARM_WHEEL_LABEL robotfarm.${robotFarm_VERSION})
set(ROBOT_FARM_WHEELHOUSE_TOOL ${CMAKE_CURRENT_LIST_DIR}/wheelhouse.py)

# Commands of a WHEEL recipe: the project's own install, and the wheelhouse verbs writing to dist.
set(ROBOT_FARM_INSTALL ${CMAKE_COMMAND} --build <BINARY_DIR> --target install)
set(ROBOT_FARM_PACK ${ROBOT_FARM_PYTHON} ${ROBOT_FARM_WHEELHOUSE_TOOL} pack --outdir <BINARY_DIR>/dist)
set(ROBOT_FARM_ADOPT ${ROBOT_FARM_PYTHON} ${ROBOT_FARM_WHEELHOUSE_TOOL} adopt --outdir <BINARY_DIR>/dist)
set(ROBOT_FARM_EXTRACT ${ROBOT_FARM_PYTHON} ${ROBOT_FARM_WHEELHOUSE_TOOL} extract --prefix ${CMAKE_INSTALL_PREFIX})
# Builds the wheel of a Python source tree with the build venv's tools.
set(ROBOT_FARM_UV_BUILD ${ROBOT_FARM_UV} build --wheel --no-build-isolation --python ${ROBOT_FARM_PYTHON})
# The same, into <BINARY_DIR>/upstream for ROBOT_FARM_ADOPT. The venv's bin leads PATH, where
# backends such as maturin look for their tools.
set(ROBOT_FARM_BUILD_WHEEL ${CMAKE_COMMAND} -E env
  --modify PATH=path_list_prepend:${ROBOT_FARM_PYTHON_VENV}/bin
  ${ROBOT_FARM_UV_BUILD} --out-dir <BINARY_DIR>/upstream)

# Every project finds this interpreter, so each binding is built for the wheels' Python; it goes by
# the names FindPython3, FindPython and FindPythonInterp read.
set(Python3_EXECUTABLE ${ROBOT_FARM_PYTHON})
set(Python_EXECUTABLE ${ROBOT_FARM_PYTHON})
set(PYTHON_EXECUTABLE ${ROBOT_FARM_PYTHON})
# The venv's SWIG, which tracks new Python releases faster than the distributions' packages.
set(SWIG_EXECUTABLE ${ROBOT_FARM_PYTHON_VENV}/bin/swig)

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
