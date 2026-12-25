#[[ Downloads FETCH_URL to FETCH_FILE, or does nothing when the file is there and its hash matches.
    CMake's own ExternalProject download gives up at the first HTTP error, such as GitHub's rate
    limit (429); run under retry.cmake, this one waits and tries again:

      cmake -P retry.cmake -- cmake -DFETCH_URL=<url> -DFETCH_FILE=<file> -DFETCH_HASH=<algorithm>=<hash>
        -P fetchArchive.cmake ]]
file(DOWNLOAD "${FETCH_URL}" "${FETCH_FILE}" EXPECTED_HASH ${FETCH_HASH} INACTIVITY_TIMEOUT 60)
