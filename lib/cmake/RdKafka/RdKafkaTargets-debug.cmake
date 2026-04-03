#----------------------------------------------------------------
# Generated CMake target import file for configuration "Debug".
#----------------------------------------------------------------

# Commands may need to know the format version.
set(CMAKE_IMPORT_FILE_VERSION 1)

# Import target "RdKafka::rdkafka" for configuration "Debug"
set_property(TARGET RdKafka::rdkafka APPEND PROPERTY IMPORTED_CONFIGURATIONS DEBUG)
set_target_properties(RdKafka::rdkafka PROPERTIES
  IMPORTED_IMPLIB_DEBUG "${_IMPORT_PREFIX}/lib/librdkafka.dll.a"
  IMPORTED_LOCATION_DEBUG "${_IMPORT_PREFIX}/bin/librdkafka.dll"
  )

list(APPEND _IMPORT_CHECK_TARGETS RdKafka::rdkafka )
list(APPEND _IMPORT_CHECK_FILES_FOR_RdKafka::rdkafka "${_IMPORT_PREFIX}/lib/librdkafka.dll.a" "${_IMPORT_PREFIX}/bin/librdkafka.dll" )

# Import target "RdKafka::rdkafka++" for configuration "Debug"
set_property(TARGET RdKafka::rdkafka++ APPEND PROPERTY IMPORTED_CONFIGURATIONS DEBUG)
set_target_properties(RdKafka::rdkafka++ PROPERTIES
  IMPORTED_IMPLIB_DEBUG "${_IMPORT_PREFIX}/lib/librdkafka++.dll.a"
  IMPORTED_LOCATION_DEBUG "${_IMPORT_PREFIX}/bin/librdkafka++.dll"
  )

list(APPEND _IMPORT_CHECK_TARGETS RdKafka::rdkafka++ )
list(APPEND _IMPORT_CHECK_FILES_FOR_RdKafka::rdkafka++ "${_IMPORT_PREFIX}/lib/librdkafka++.dll.a" "${_IMPORT_PREFIX}/bin/librdkafka++.dll" )

# Commands beyond this point should not need to know the version.
set(CMAKE_IMPORT_FILE_VERSION)
