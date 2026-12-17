#[[ Runs the command after "--" until it succeeds, backing off 2, 4, 8, 16 and 32 seconds, so a
    transient network failure costs a retry instead of the build:

      cmake -P retry.cmake -- git submodule update --init --recursive ]]
set(RETRY_COMMAND "")
set(RETRY_IN_COMMAND FALSE)
math(EXPR RETRY_LAST_ARGUMENT "${CMAKE_ARGC} - 1")
foreach(RETRY_INDEX RANGE ${RETRY_LAST_ARGUMENT})
  if(RETRY_IN_COMMAND)
    list(APPEND RETRY_COMMAND "${CMAKE_ARGV${RETRY_INDEX}}")
  elseif(CMAKE_ARGV${RETRY_INDEX} STREQUAL "--")
    set(RETRY_IN_COMMAND TRUE)
  endif()
endforeach()

foreach(RETRY_DELAY 2 4 8 16 32 0)
  execute_process(COMMAND ${RETRY_COMMAND} RESULT_VARIABLE RETRY_RESULT)
  if(RETRY_RESULT EQUAL 0)
    return()
  elseif(RETRY_DELAY EQUAL 0)
    message(FATAL_ERROR "'${RETRY_COMMAND}' failed six times.")
  endif()
  message(NOTICE "'${RETRY_COMMAND}' failed (${RETRY_RESULT}); retrying in ${RETRY_DELAY} s.")
  execute_process(COMMAND ${CMAKE_COMMAND} -E sleep ${RETRY_DELAY})
endforeach()
