cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: the client of Tracy 0.15.1, unmodified (VERSION.txt), BSD 3-clause licence.
#  - Only src/core/tracy_link.cpp includes it (all of it, in one piece) and sets its options.
#  - src/CMakeLists.txt compiles that file without our strict warnings.
# =============================================================================

add_library(ext_third_party INTERFACE)
target_include_directories(ext_third_party SYSTEM INTERFACE "${CMAKE_CURRENT_LIST_DIR}/tracy/public" "${CMAKE_CURRENT_LIST_DIR}")
if(WIN32)
  target_link_libraries(ext_third_party INTERFACE ws2_32 advapi32 user32 psapi)
elseif(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
elseif(ANDROID)
  target_link_libraries(ext_third_party INTERFACE log dl)
endif()
