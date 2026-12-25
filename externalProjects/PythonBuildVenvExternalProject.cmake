# Wheels carry this interpreter's cpXY tag. Ubuntu 24.04 gets python3.14 from deadsnakes.
set(ROBOT_FARM_PYTHON_EXECUTABLE python3.14 CACHE STRING
  "Interpreter, by name or path, that every Python binding and wheel is built for")

robot_farm_add_project(PythonBuildVenvExternalProject
  DOWNLOAD_COMMAND ""
  CONFIGURE_COMMAND ${ROBOT_FARM_UV} venv --clear --no-managed-python --python ${ROBOT_FARM_PYTHON_EXECUTABLE} ${ROBOT_FARM_PYTHON_VENV}
  BUILD_COMMAND ${ROBOT_FARM_UV} pip install --python ${ROBOT_FARM_PYTHON} --group ${robotFarm_SOURCE_DIR}/pyproject.toml:build
  INSTALL_COMMAND "")
