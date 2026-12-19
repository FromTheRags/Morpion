if(NOT DEFINED EXECUTABLE OR NOT DEFINED DESTINATION OR NOT DEFINED MINGW_BIN_DIR)
    message(FATAL_ERROR "EXECUTABLE, DESTINATION, and MINGW_BIN_DIR must be set.")
endif()

# Optional: DLLs loaded at runtime (LoadLibrary) that the linker cannot see,
# e.g. -DEXTRA_DLLS=SDL2.dll,SDL3.dll for sdl12-compat. Names are relative to MINGW_BIN_DIR.
set(EXTRA_LIBRARIES "")
if(DEFINED EXTRA_DLLS AND NOT EXTRA_DLLS STREQUAL "")
    string(REPLACE "," ";" EXTRA_DLLS_LIST "${EXTRA_DLLS}")
    foreach(DLL IN LISTS EXTRA_DLLS_LIST)
        if(NOT EXISTS "${MINGW_BIN_DIR}/${DLL}")
            message(FATAL_ERROR "Extra DLL not found: ${MINGW_BIN_DIR}/${DLL}")
        endif()
        list(APPEND EXTRA_LIBRARIES "${MINGW_BIN_DIR}/${DLL}")
    endforeach()
endif()

if(POLICY CMP0207)
    cmake_policy(SET CMP0207 NEW)
endif()

file(GET_RUNTIME_DEPENDENCIES
    EXECUTABLES "${EXECUTABLE}"
    LIBRARIES ${EXTRA_LIBRARIES}
    DIRECTORIES "${MINGW_BIN_DIR}"
    RESOLVED_DEPENDENCIES_VAR RUNTIME_DEPENDENCIES
    UNRESOLVED_DEPENDENCIES_VAR UNRESOLVED_DEPENDENCIES
    # API sets Windows (api-ms-win-crt-* pour UCRT, etc.) : DLL virtuelles fournies par le systeme
    PRE_EXCLUDE_REGEXES "^[Aa][Pp][Ii]-[Mm][Ss]-.*" "^[Ee][Xx][Tt]-[Mm][Ss]-.*"
    POST_EXCLUDE_REGEXES ".*[/\\\\][Ww][Ii][Nn][Dd][Oo][Ww][Ss][/\\\\][Ss][Yy][Ss][Tt][Ee][Mm]32[/\\\\].*"
)

if(UNRESOLVED_DEPENDENCIES)
    message(FATAL_ERROR "Unresolved runtime dependencies: ${UNRESOLVED_DEPENDENCIES}")
endif()

foreach(DEPENDENCY IN LISTS RUNTIME_DEPENDENCIES EXTRA_LIBRARIES)
    file(COPY "${DEPENDENCY}" DESTINATION "${DESTINATION}")
endforeach()
