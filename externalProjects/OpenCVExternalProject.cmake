#[[ Only options that differ from OpenCV's own Linux defaults are set; detection and platform
    gating stay with OpenCV. Contrib, which holds the CUDA modules, builds unless
    ROBOT_FARM_SKIP_OpenCVContribExternalProject is set; pass -DOPENCV_ENABLE_NONFREE=ON for its
    non-free algorithms, after checking their licences. ]]
set(OPENCV_VERSION 5.1.0)

robot_farm_add_project(OpenCVContribExternalProject
  URL "https://github.com/opencv/opencv_contrib/archive/refs/tags/${OPENCV_VERSION}.tar.gz"
  URL_HASH SHA256=6aee68285f0e7b7bf77d3656bc6568820c6f15704860fc0922def357d40ebeff
  CONFIGURE_COMMAND ""
  BUILD_COMMAND ""
  INSTALL_COMMAND "")

set(OPENCV_CMAKE_ARGS
  # contrib's sfm includes glog 0.7 the legacy way, which needs this define.
  -DCMAKE_CXX_FLAGS:STRING=-DGLOG_USE_GLOG_EXPORT

  -DBUILD_JAVA:BOOL=OFF
  -DBUILD_opencv_apps:BOOL=OFF
  -DBUILD_opencv_cudacodec:BOOL=OFF
  -DBUILD_PACKAGE:BOOL=OFF
  -DBUILD_PERF_TESTS:BOOL=OFF
  # robotFarm's protobuf, for which the ONNX reader's code has to be generated again.
  -DBUILD_PROTOBUF:BOOL=OFF
  -DPROTOBUF_UPDATE_FILES:BOOL=ON
  -DBUILD_TESTS:BOOL=OFF
  -DCV_TRACE:BOOL=OFF
  -DENABLE_CCACHE:BOOL=OFF
  -DENABLE_CUDA_FIRST_CLASS_LANGUAGE:BOOL=ON
  -DENABLE_FAST_MATH:BOOL=ON
  -DENABLE_OMIT_FRAME_POINTER:BOOL=OFF
  -DOPENCV_ENABLE_MEMALIGN:BOOL=OFF
  -DOPENCV_GENERATE_SETUPVARS:BOOL=OFF

  -DWITH_1394:BOOL=ON
  -DWITH_GDAL:BOOL=ON
  -DWITH_GPHOTO2:BOOL=ON
  # highgui takes one GUI backend; Qt6 supersedes GTK3 and VTK already brings it.
  -DWITH_GTK:BOOL=OFF
  -DWITH_JASPER:BOOL=OFF
  -DWITH_JPEGXL:BOOL=ON
  -DWITH_OPENGL:BOOL=ON
  -DWITH_OPENMP:BOOL=ON
  -DWITH_QT:BOOL=ON
  -DWITH_TBB:BOOL=ON
  -DWITH_VULKAN:BOOL=ON

  # The build venv's interpreter carries NumPy 2, whose headers the bindings compile against.
  -DBUILD_opencv_python3:BOOL=ON
  -DPYTHON3_EXECUTABLE:FILEPATH=${ROBOT_FARM_PYTHON})

if(NOT ROBOT_FARM_SKIP_OpenCVContribExternalProject)
  externalproject_get_property(OpenCVContribExternalProject SOURCE_DIR)
  list(APPEND OPENCV_CMAKE_ARGS
    -DOPENCV_EXTRA_MODULES_PATH:PATH=${SOURCE_DIR}/modules
    -DWITH_CUDA:BOOL=ON
    -DCUDA_FAST_MATH:BOOL=ON)
endif()

# PyPI publishes cv2 under four names; the other three alias this one, so none pulls a second cv2.
set(OPENCV_WHEEL_ALIASES opencv-python-headless opencv-contrib-python opencv-contrib-python-headless)
set(OPENCV_WHEEL_VERSION ${OPENCV_VERSION}+${ROBOT_FARM_WHEEL_LABEL})
set(OPENCV_ALIAS_COMMANDS "")
foreach(OPENCV_WHEEL_ALIAS IN LISTS OPENCV_WHEEL_ALIASES)
  list(APPEND OPENCV_ALIAS_COMMANDS
    COMMAND ${ROBOT_FARM_PACK}
      --name ${OPENCV_WHEEL_ALIAS}
      --version ${OPENCV_WHEEL_VERSION}
      --requires opencv-python==${OPENCV_WHEEL_VERSION}
      --pure)
endforeach()

#[[ The patch accepts CMake's special CUDA architecture values (all, native), as proposed upstream,
    and replaces the FlatBuffers copy in OpenCV's sources, for which it has no option, with
    robotFarm's. HarfBuzz stays OpenCV's own: it draws text with an interface that Ubuntu's HarfBuzz
    does not have yet. ]]
# cv2 installs as a bare module; its wheel takes the name ultralytics and most of PyPI require.
robot_farm_add_project(OpenCVExternalProject
  WHEEL
  URL "https://github.com/opencv/opencv/archive/refs/tags/${OPENCV_VERSION}.tar.gz"
  URL_HASH SHA256=638c1dae7e37e45afea21aa217dc667ad7cf57acc66cdf652c074f1e0e5ad6d2
  PATCH opencv.patch
  INSTALL_COMMAND ${ROBOT_FARM_INSTALL}
    COMMAND ${ROBOT_FARM_PACK}
      --name opencv-python
      --version ${OPENCV_WHEEL_VERSION}
      --requires numpy>=2
      --prefix ${CMAKE_INSTALL_PREFIX}
      cv2
    ${OPENCV_ALIAS_COMMANDS}
  DEPENDS
    CeresSolverExternalProject
    Eigen3ExternalProject
    FlatBuffersExternalProject
    GdalExternalProject
    GFlagsExternalProject
    GlogExternalProject
    LibavifExternalProject
    OgreExternalProject
    OpenCVContribExternalProject
    ProtobufExternalProject
    Python3ExternalProject
    VTKExternalProject
  CMAKE_ARGS ${OPENCV_CMAKE_ARGS})
