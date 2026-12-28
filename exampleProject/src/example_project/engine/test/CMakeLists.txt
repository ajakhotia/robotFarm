find_package(GTest REQUIRED)
include(GoogleTest)

add_executable(engineTest
  inferenceEngineTest.cpp)

target_link_libraries(engineTest
  PRIVATE exampleProject::engine
  PRIVATE GTest::gtest_main)

target_compile_options(engineTest
  PRIVATE $<$<CXX_COMPILER_ID:Clang>:-Wall -Wextra -pedantic -Werror>
  PRIVATE $<$<CXX_COMPILER_ID:GNU>:-Wall -Wextra -pedantic -Werror>)

# The tests run in the project's root directory, where they find resources/.
gtest_discover_tests(engineTest
  WORKING_DIRECTORY ${PROJECT_SOURCE_DIR})
