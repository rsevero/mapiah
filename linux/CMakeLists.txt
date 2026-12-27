# Project-level configuration.
cmake_minimum_required(VERSION 3.10)
project(runner LANGUAGES CXX)

# The name of the executable created for the application. Change this to change
# the on-disk name of your application.
set(BINARY_NAME "mapiah")
# The unique GTK application identifier for this application. See:
# https://wiki.gnome.org/HowDoI/ChooseApplicationID
set(APPLICATION_ID "org.mapiah.mapiah")

# Explicitly opt in to modern CMake behaviors to avoid warnings with recent
# versions of CMake.
cmake_policy(SET CMP0063 NEW)

# Load bundled libraries from the lib/ directory relative to the binary.
set(CMAKE_INSTALL_RPATH "$ORIGIN/lib")

# Root filesystem for cross-building.
if(FLUTTER_TARGET_PLATFORM_SYSROOT)
  set(CMAKE_SYSROOT ${FLUTTER_TARGET_PLATFORM_SYSROOT})
  set(CMAKE_FIND_ROOT_PATH ${CMAKE_SYSROOT})
  set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
  set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
  set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
  set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
endif()

# Define build configuration options.
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE "Debug" CACHE
    STRING "Flutter build mode" FORCE)
  set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
    "Debug" "Profile" "Release")
endif()

# Compilation settings that should be applied to most targets.
#
# Be cautious about adding new options here, as plugins use this function by
# default. In most cases, you should add new options to specific targets instead
# of modifying this function.
function(APPLY_STANDARD_SETTINGS TARGET)
  target_compile_features(${TARGET} PUBLIC cxx_std_14)
  target_compile_options(${TARGET} PRIVATE -Wall -Werror)
  target_compile_options(${TARGET} PRIVATE "$<$<NOT:$<CONFIG:Debug>>:-O3>")
  target_compile_definitions(${TARGET} PRIVATE "$<$<NOT:$<CONFIG:Debug>>:NDEBUG>")
endfunction()

# Flutter library and tool build rules.
set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")
add_subdirectory(${FLUTTER_MANAGED_DIR})

# System-level dependencies.
find_package(PkgConfig REQUIRED)
pkg_check_modules(GTK REQUIRED IMPORTED_TARGET gtk+-3.0)
# Moves the mouse pointer on Wayland: see pointer_warp.cc. GTK's development
# files bring it along.
pkg_check_modules(WAYLAND_CLIENT IMPORTED_TARGET wayland-client)

add_definitions(-DAPPLICATION_ID="${APPLICATION_ID}")

# Define the application target. To change its name, change BINARY_NAME above,
# not the value here, or `flutter run` will no longer work.
#
# Any new source files that you add to the application should be added here.
add_executable(${BINARY_NAME}
  "main.cc"
  "my_application.cc"
  "pointer_warp.cc"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
)

# Apply the standard set of build settings. This can be removed for applications
# that need different build settings.
apply_standard_settings(${BINARY_NAME})

# The Mapiah Multiwindow build (`--flavor multiwindow`) starts its windows
# from Dart, through Flutter's multi-window API. See
# docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md. It
# always runs on its own: it shares the regular build's application ID, so
# handing files over would mix the two builds.
#
# Release builds of the regular build hand the files of a later launch to
# the running Mapiah; debug and profile builds always run on their own. See
# docs/plans/2026-12-13-file-associations.md, decisions 17 and 20.
if(FLUTTER_APP_FLAVOR STREQUAL "multiwindow")
  target_compile_definitions(${BINARY_NAME} PRIVATE MAPIAH_MULTI_WINDOW)
else()
  target_compile_definitions(${BINARY_NAME} PRIVATE
    "$<$<CONFIG:Release>:MAPIAH_SINGLE_INSTANCE>")
endif()

# Add dependency libraries. Add any application-specific dependencies here.
target_link_libraries(${BINARY_NAME} PRIVATE flutter)
target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::GTK)
if(WAYLAND_CLIENT_FOUND)
  target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::WAYLAND_CLIENT)
  target_compile_definitions(${BINARY_NAME} PRIVATE MAPIAH_WAYLAND_CLIENT)
endif()

# Run the Flutter tool portions of the build. This must not be removed.
add_dependencies(${BINARY_NAME} flutter_assemble)

# Only the install-generated bundle's copy of the executable will launch
# correctly, since the resources must in the right relative locations. To avoid
# people trying to run the unbundled copy, put it in a subdirectory instead of
# the default top-level location.
set_target_properties(${BINARY_NAME}
  PROPERTIES
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/intermediates_do_not_run"
)


# Only the Android plugins use the jni plugin, but Flutter adds it to every
# build. Where it finds Java, as on GitHub's machines, it makes libdartjni.so,
# which needs Java to run. Without Java it makes nothing: tell it there is none.
set(CMAKE_DISABLE_FIND_PACKAGE_JNI TRUE)

# Generated plugin build rules, which manage building the plugins and adding
# them to the application.
include(flutter/generated_plugins.cmake)

# native_mouse_cursor 1.2.1 has a function that is unused, an error with
# -Werror, when wayland-protocols isn't installed.
target_compile_options(native_mouse_cursor_plugin PRIVATE
  -Wno-error=unused-function)


# === Installation ===
# By default, "installing" just makes a relocatable bundle in the build
# directory.
set(BUILD_BUNDLE_DIR "${PROJECT_BINARY_DIR}/bundle")
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "${BUILD_BUNDLE_DIR}" CACHE PATH "..." FORCE)
endif()

# Start with a clean build bundle directory every time.
install(CODE "
  file(REMOVE_RECURSE \"${BUILD_BUNDLE_DIR}/\")
  " COMPONENT Runtime)

set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}/lib")

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

foreach(bundled_library ${PLUGIN_BUNDLED_LIBRARIES})
  install(FILES "${bundled_library}"
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endforeach(bundled_library)

# Copy the native assets provided by the build.dart from all packages.
set(NATIVE_ASSETS_DIR "${PROJECT_BUILD_DIR}native_assets/linux/")
install(DIRECTORY "${NATIVE_ASSETS_DIR}"
   DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
   COMPONENT Runtime)

# Fully re-copy the assets directory on each build to avoid having stale files
# from a previous install.
set(FLUTTER_ASSET_DIR_NAME "flutter_assets")
install(CODE "
  file(REMOVE_RECURSE \"${INSTALL_BUNDLE_DATA_DIR}/${FLUTTER_ASSET_DIR_NAME}\")
  " COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/${FLUTTER_ASSET_DIR_NAME}"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}" COMPONENT Runtime)

# The window icon in several sizes, for window managers that show the icon
# the window sets (_NET_WM_ICON), such as xfwm4: see set_window_icon in
# my_application.cc.
set(WINDOW_ICON_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../assets/icons")
install(FILES
  "${WINDOW_ICON_DIR}/m-16x16.png"
  "${WINDOW_ICON_DIR}/m-32x32.png"
  "${WINDOW_ICON_DIR}/m-48x48.png"
  "${WINDOW_ICON_DIR}/m-64x64.png"
  "${WINDOW_ICON_DIR}/m-128x128.png"
  "${WINDOW_ICON_DIR}/m-256x256.png"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}/icons" COMPONENT Runtime)

# The git information of the build (commit, its date and time, latest
# release tag, uncommitted changes) for the About dialog, written by
# scripts/write_build_info.dart at each install, that is, at each `flutter
# run` and `flutter build`. FLUTTER_ROOT comes from Flutter's generated
# configuration, read in a function so its variables stay out of this scope.
function(mapiah_read_flutter_root)
  include("${CMAKE_CURRENT_SOURCE_DIR}/flutter/ephemeral/generated_config.cmake")
  set(MAPIAH_FLUTTER_ROOT "${FLUTTER_ROOT}" PARENT_SCOPE)
endfunction()
mapiah_read_flutter_root()
set(MAPIAH_DART "${MAPIAH_FLUTTER_ROOT}/bin/cache/dart-sdk/bin/dart")
set(MAPIAH_BUILD_INFO_FILE "${INSTALL_BUNDLE_DATA_DIR}/build_info.json")
install(CODE "
  file(REMOVE \"${MAPIAH_BUILD_INFO_FILE}\")
  execute_process(COMMAND
    \"${MAPIAH_DART}\"
    \"${CMAKE_CURRENT_SOURCE_DIR}/../scripts/write_build_info.dart\"
    \"${MAPIAH_BUILD_INFO_FILE}\")
  " COMPONENT Runtime)

# Install the AOT library on non-Debug builds only.
if(NOT CMAKE_BUILD_TYPE MATCHES "Debug")
  install(FILES "${AOT_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endif()
