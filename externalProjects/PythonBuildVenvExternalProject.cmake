# Wheels carry this interpreter's cpXY tag. Ubuntu 22.04 and 24.04 get python3.14 from deadsnakes.
set(ROBOT_FARM_PYTHON_EXECUTABLE python3.14 CACHE STRING
  "Interpreter, by name or path, that every Python binding and wheel is built for")

robot_farm_add_project(PythonBuildVenvExternalProject
  DOWNLOAD_COMMAND ""
  CONFIGURE_COMMAND ${ROBOT_FARM_PYTHON_EXECUTABLE} -m venv --clear ${ROBOT_FARM_PYTHON_VENV}
  BUILD_COMMAND ${ROBOT_FARM_PYTHON} -m pip install --upgrade pip
    COMMAND ${ROBOT_FARM_PYTHON} -m pip install --requirement ${robotFarm_SOURCE_DIR}/cmake/pythonBuildRequirements.txt
  INSTALL_COMMAND "")
