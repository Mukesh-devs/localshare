cmake_minimum_required(VERSION 3.14)
project(local_share LANGUAGES CXX)

set(BINARY_NAME "local_share")
set(APPLICATION_ID "com.localshare.local_share")

cmake_policy(SET CMP0063 NEW)

set(CMAKE_INSTALL_RPATH "$ORIGIN/lib")

set(CMAKE_CXX_VISIBILITY_PRESET hidden)
set(CMAKE_VISIBILITY_INLINES_HIDDEN YES)

add_subdirectory(${FLUTTER_MANAGED_DIR} flutter)

add_executable(${BINARY_NAME}
  "main.cc"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
)

apply_standard_settings(${BINARY_NAME})

target_compile_definitions(${BINARY_NAME} PRIVATE "APPLICATION_ID=\"${APPLICATION_ID}\"")
target_compile_features(${BINARY_NAME} PUBLIC cxx_std_14)
target_compile_options(${BINARY_NAME} PRIVATE -Wall -Werror)

target_link_libraries(${BINARY_NAME} PRIVATE flutter)
target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::GTK)

add_dependencies(${BINARY_NAME} flutter_assemble)

include(${FLUTTER_MANAGED_DIR}/generated_plugins.cmake)

set(local_share_bundled_libraries
  ""
  PARENT_SCOPE
)
