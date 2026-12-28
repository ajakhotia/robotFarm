include(ExternalProject)

set(ROBOT_FARM_DOWNLOAD_DIR "" CACHE PATH
  "Keeps source archives here, one directory per project, for later builds [Default: the build directory]")

## Declares an external project of this super build: its pinned source, the projects it
## builds on, and what it needs beyond the forwarded cache arguments.
##
## Usage:
##   robot_farm_add_project(<name>
##     [SHARED_ONLY]
##     [SKIP_BY_DEFAULT]
##     [HEAVY]
##     [WHEEL]
##     [URL <url> URL_HASH <algorithm>=<hash> | GIT_REPOSITORY <repository> GIT_TAG <tag>]
##     [PATCH <file>]
##     [<externalproject_add argument>...]
##     [DEPENDS <project>...]
##     [CMAKE_ARGS <argument>...])
##
## The pin (URL, or GIT_TAG for a git source) becomes the cache entry
## ROBOT_FARM_<NAME>_URL or ROBOT_FARM_<NAME>_GIT_TAG, where NAME is the project name without
## its ExternalProject suffix, upper-cased. Overriding it builds that source instead.
##
## @param SHARED_ONLY The project cannot be consumed as static libraries and is skipped in
##   static builds.
## @param SKIP_BY_DEFAULT ROBOT_FARM_SKIP_<name> defaults to ON, for a project the host usually
##   provides.
## @param HEAVY The project's files need several GB of memory each to compile. Heavy projects build one
##   at a time, while other projects keep building beside them.
## @param WHEEL The project builds Python wheels into <BINARY_DIR>/dist with ROBOT_FARM_PYTHON;
##   once it installs, they are published to the wheelhouse (see robotFarmPython.cmake).
##
## Every project builds after the build venv, whose interpreter it is configured to find.
## @param URL_HASH Checked only for the default pin. An archive with a hash is downloaded under
##   retries, and not at all when ROBOT_FARM_DOWNLOAD_DIR already holds it.
## @param PATCH A file under patches/, applied only to the default pin.
## @param DEPENDS Projects that build first; the recipe of each one not yet declared is included.
## @param CMAKE_ARGS Follows the forwarded cache arguments.
##
## DEPENDS and CMAKE_ARGS take every argument up to the next keyword of this function, so they
## come after the externalproject_add arguments.
##
## Without a source or externalproject_add arguments the project is an aggregate: a target that
## builds its DEPENDS. The option ROBOT_FARM_SKIP_<name> skips any project; a skipped project is
## an empty target that still orders its DEPENDS.
function(robot_farm_add_project RFAP_NAME)
  if(TARGET ${RFAP_NAME})
    return()
  endif()

  set(OPTIONS_ARGUMENTS SHARED_ONLY SKIP_BY_DEFAULT HEAVY WHEEL)
  set(SINGLE_VALUE_ARGUMENTS URL URL_HASH GIT_REPOSITORY GIT_TAG PATCH)
  set(MULTI_VALUE_ARGUMENTS DEPENDS CMAKE_ARGS)

  # PARSE_ARGV keeps empty values, such as CONFIGURE_COMMAND "", that ${ARGN} would drop.
  cmake_parse_arguments(PARSE_ARGV 1 "RFAP_PARAM"
    "${OPTIONS_ARGUMENTS}"
    "${SINGLE_VALUE_ARGUMENTS}"
    "${MULTI_VALUE_ARGUMENTS}")

  if(NOT RFAP_NAME STREQUAL PythonBuildVenvExternalProject)
    list(APPEND RFAP_PARAM_DEPENDS PythonBuildVenvExternalProject)
  endif()

  foreach(RFAP_DEPENDENCY IN LISTS RFAP_PARAM_DEPENDS)
    if(NOT TARGET ${RFAP_DEPENDENCY})
      include(${ROBOT_FARM_PROJECT_DIR}/${RFAP_DEPENDENCY}.cmake)
    endif()
  endforeach()

  string(REGEX REPLACE "ExternalProject$" "" RFAP_SHORT_NAME ${RFAP_NAME})
  string(TOUPPER ${RFAP_SHORT_NAME} RFAP_CACHE_STEM)

  option(ROBOT_FARM_SKIP_${RFAP_NAME} "Skip ${RFAP_SHORT_NAME}" ${RFAP_PARAM_SKIP_BY_DEFAULT})

  set(RFAP_SKIPPED ${ROBOT_FARM_SKIP_${RFAP_NAME}})
  if(RFAP_PARAM_SHARED_ONLY AND NOT BUILD_SHARED_LIBS)
    set(RFAP_SKIPPED ON)
  endif()

  set(RFAP_SOURCE "")
  set(RFAP_HASH "")
  set(RFAP_PATCH "")
  if(RFAP_PARAM_URL OR RFAP_PARAM_GIT_REPOSITORY)
    if(RFAP_PARAM_URL)
      set(RFAP_PIN_KEY URL)
      set(RFAP_DEFAULT_PIN ${RFAP_PARAM_URL})
    else()
      set(RFAP_PIN_KEY GIT_TAG)
      set(RFAP_DEFAULT_PIN ${RFAP_PARAM_GIT_TAG})
    endif()

    set(RFAP_PIN_ENTRY ROBOT_FARM_${RFAP_CACHE_STEM}_${RFAP_PIN_KEY})
    set(${RFAP_PIN_ENTRY} ${RFAP_DEFAULT_PIN} CACHE STRING "Pinned ${RFAP_PIN_KEY} of ${RFAP_SHORT_NAME}")

    set(RFAP_SOURCE ${RFAP_PIN_KEY} ${${RFAP_PIN_ENTRY}})
    if(RFAP_PARAM_GIT_REPOSITORY)
      list(PREPEND RFAP_SOURCE GIT_REPOSITORY ${RFAP_PARAM_GIT_REPOSITORY})
    endif()

    if(RFAP_PARAM_URL)
      set(RFAP_DOWNLOAD_DIR ${CMAKE_BINARY_DIR}/${RFAP_SHORT_NAME}/download)
      if(ROBOT_FARM_DOWNLOAD_DIR)
        set(RFAP_DOWNLOAD_DIR ${ROBOT_FARM_DOWNLOAD_DIR}/${RFAP_SHORT_NAME})
      endif()
      get_filename_component(RFAP_ARCHIVE ${${RFAP_PIN_ENTRY}} NAME)
      list(APPEND RFAP_SOURCE DOWNLOAD_DIR ${RFAP_DOWNLOAD_DIR} DOWNLOAD_NAME ${RFAP_ARCHIVE})
    endif()
    if(RFAP_PARAM_URL_HASH AND "${${RFAP_PIN_ENTRY}}" STREQUAL "${RFAP_DEFAULT_PIN}")
      set(RFAP_HASH ${RFAP_PARAM_URL_HASH})
      list(APPEND RFAP_SOURCE URL_HASH ${RFAP_HASH})
    endif()

    # ExternalProject fetches submodules once; the patch step fetches them under retries instead.
    if(RFAP_PARAM_GIT_REPOSITORY)
      list(APPEND RFAP_PATCH
        COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_FUNCTION_LIST_DIR}/retry.cmake --
          git submodule update --init --recursive)
    endif()
    if(RFAP_PARAM_PATCH AND "${${RFAP_PIN_ENTRY}}" STREQUAL "${RFAP_DEFAULT_PIN}")
      list(APPEND RFAP_PATCH COMMAND patch -p1 -i ${ROBOT_FARM_PATCH_DIR}/${RFAP_PARAM_PATCH})
    endif()
    if(RFAP_PATCH)
      list(POP_FRONT RFAP_PATCH)
      list(PREPEND RFAP_PATCH PATCH_COMMAND)
    endif()
  endif()

  if(RFAP_SKIPPED OR NOT (RFAP_SOURCE OR DEFINED RFAP_PARAM_UNPARSED_ARGUMENTS))
    add_custom_target(${RFAP_NAME})
  else()
    set(RFAP_ARGUMENTS
      PREFIX ${CMAKE_BINARY_DIR}/${RFAP_SHORT_NAME}
      ${RFAP_SOURCE}
      ${RFAP_PATCH}
      DOWNLOAD_NO_PROGRESS ON
      LIST_SEPARATOR ${ROBOT_FARM_LIST_SEPARATOR})

    if(RFAP_PARAM_GIT_REPOSITORY)
      list(APPEND RFAP_ARGUMENTS GIT_SUBMODULES "")
    endif()
    # Ninja runs one step at a time among those that use the terminal.
    if(RFAP_PARAM_HEAVY)
      list(APPEND RFAP_ARGUMENTS USES_TERMINAL_BUILD ON)
    endif()
    if(DEFINED RFAP_PARAM_UNPARSED_ARGUMENTS)
      list(APPEND RFAP_ARGUMENTS "${RFAP_PARAM_UNPARSED_ARGUMENTS}")
    endif()

    list(APPEND RFAP_ARGUMENTS
      CMAKE_ARGS
        ${ROBOT_FARM_FORWARDED_CMAKE_ARGS}
        ${RFAP_PARAM_CMAKE_ARGS})

    # Quoted, so the empty values survive into externalproject_add.
    externalproject_add(${RFAP_NAME} "${RFAP_ARGUMENTS}")

    # Runs before ExternalProject's own download, which then finds the verified archive in place.
    if(RFAP_HASH)
      externalproject_add_step(${RFAP_NAME} fetch
        COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_FUNCTION_LIST_DIR}/retry.cmake --
          ${CMAKE_COMMAND}
          -DFETCH_URL=${${RFAP_PIN_ENTRY}}
          -DFETCH_FILE=${RFAP_DOWNLOAD_DIR}/${RFAP_ARCHIVE}
          -DFETCH_HASH=${RFAP_HASH}
          -P ${CMAKE_CURRENT_FUNCTION_LIST_DIR}/fetchArchive.cmake
        DEPENDEES mkdir
        DEPENDERS download
        INDEPENDENT TRUE)
    endif()

    if(RFAP_PARAM_WHEEL)
      externalproject_add_step(${RFAP_NAME} wheel
        COMMAND ${ROBOT_FARM_PYTHON} ${ROBOT_FARM_WHEELHOUSE_TOOL} publish --uv ${ROBOT_FARM_UV} ${ROBOT_FARM_WHEELHOUSE} <BINARY_DIR>/dist
        DEPENDEES install)
    endif()

    set_property(GLOBAL APPEND PROPERTY ROBOT_FARM_BUILD_LIST ${RFAP_NAME})
  endif()

  if(RFAP_PARAM_DEPENDS)
    add_dependencies(${RFAP_NAME} ${RFAP_PARAM_DEPENDS})
  endif()
endfunction()
