cmake_minimum_required(VERSION 3.14)
project(runner LANGUAGES CXX)

# Define the application target. To change its name, change BINARY_NAME in the
# top-level CMakeLists.txt, not the value here, or `flutter run` will no longer
# work.
#
# Any new source files that you add to the application should be added here.
add_executable(${BINARY_NAME} WIN32
  "flutter_window.cpp"
  "main.cpp"
  "single_instance.cpp"
  "utils.cpp"
  "win32_window.cpp"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
  "Runner.rc"
  "runner.exe.manifest"
)

# Apply the standard set of build settings. This can be removed for applications
# that need different build settings.
apply_standard_settings(${BINARY_NAME})

# Add preprocessor definitions for the build version.
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION=\"${FLUTTER_VERSION}\"")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_MAJOR=${FLUTTER_VERSION_MAJOR}")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_MINOR=${FLUTTER_VERSION_MINOR}")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_PATCH=${FLUTTER_VERSION_PATCH}")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_BUILD=${FLUTTER_VERSION_BUILD}")

# Disable Windows macros that collide with C++ standard library functions.
target_compile_definitions(${BINARY_NAME} PRIVATE "NOMINMAX")

# The Mapiah Multiwindow build (`--flavor multiwindow`) starts its windows
# from Dart, through Flutter's multi-window API. See
# docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md. It
# always runs on its own: it has no window of its own to receive files on
# (FlutterWindow), and handing files over would mix the two builds.
#
# Release builds of the regular build hand the files of a later launch to
# the running Mapiah; debug and profile builds always run on their own. See
# docs/plans/2026-12-13-file-associations.md, decisions 17 and 21.
if(FLUTTER_APP_FLAVOR STREQUAL "multiwindow")
  target_compile_definitions(${BINARY_NAME} PRIVATE MAPIAH_MULTI_WINDOW)
  target_sources(${BINARY_NAME} PRIVATE
    "light_title_bar_filter.cpp" "panel_move_filter.cpp")
else()
  target_compile_definitions(${BINARY_NAME} PRIVATE
    "$<$<CONFIG:Release>:MAPIAH_SINGLE_INSTANCE>")
endif()

# Add dependency libraries and include directories. Add any application-specific
# dependencies here.
target_link_libraries(${BINARY_NAME} PRIVATE flutter flutter_wrapper_app)
if(FLUTTER_APP_FLAVOR STREQUAL "multiwindow")
  target_link_libraries(${BINARY_NAME} PRIVATE "dwmapi.lib")
endif()
target_include_directories(${BINARY_NAME} PRIVATE "${CMAKE_SOURCE_DIR}")

# Run the Flutter tool portions of the build. This must not be removed.
add_dependencies(${BINARY_NAME} flutter_assemble)
