#[[ Runs the command after "--" until it succeeds, waiting 5, 15, 60, 180 and 600 seconds
    between tries, so a network failure or a server's rate limit costs a wait instead of the build:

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

foreach(RETRY_DELAY 5 15 60 180 600 0)
  execute_process(COMMAND ${RETRY_COMMAND} RESULT_VARIABLE RETRY_RESULT)
  if(RETRY_RESULT EQUAL 0)
    return()
  elseif(RETRY_DELAY EQUAL 0)
    message(FATAL_ERROR "'${RETRY_COMMAND}' failed six times.")
  endif()
  message(NOTICE "'${RETRY_COMMAND}' failed (${RETRY_RESULT}); retrying in ${RETRY_DELAY} s.")
  execute_process(COMMAND ${CMAKE_COMMAND} -E sleep ${RETRY_DELAY})
endforeach()
