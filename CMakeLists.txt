cmake_minimum_required(VERSION 3.22)
project(AetherUI VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(AETHER_BUILD_SHARED "Build AetherUI as shared libraries" OFF)
option(AETHER_BUILD_GALLERY "Build AetherGallery showcase app" ${PROJECT_IS_TOP_LEVEL})
option(AETHER_INSTALL_GALLERY "Install AetherGallery executable during cmake --install" OFF)
option(AETHER_BUILD_TESTS "Build unit and QML tests" ${PROJECT_IS_TOP_LEVEL})
option(AETHER_REBAKE_SHADERS "Re-bake GLSL shaders via qsb during build" OFF)

set(QT_QML_GENERATE_QMLLS_INI ON CACHE BOOL "Generate .qmlls.ini for IDE/qmlls support")

find_package(Qt6 6.8.3 REQUIRED COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
    QuickTemplates2
    QuickLayouts
    QuickDialogs2
)
find_package(Qt6 6.8.3 QUIET COMPONENTS QuickVectorImage)

if(AETHER_BUILD_TESTS)
    find_package(Qt6 6.8.3 REQUIRED COMPONENTS Test QuickTest)
endif()

# Activates QTP0001 (:/qt/qml), QTP0004 (subdirectory qmldir prefer), QTP0005 (TARGET IMPORTS)
qt_standard_project_setup(REQUIRES 6.8)

if(PROJECT_IS_TOP_LEVEL)
    set(QT_QML_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml")
    list(APPEND QML_IMPORT_PATH "${QT_QML_OUTPUT_DIRECTORY}")
endif()

add_subdirectory(third_party/mcu)
add_subdirectory(src/Aether/UI/Impl)
add_subdirectory(src/Aether/UI)

if(AETHER_BUILD_GALLERY)
    add_subdirectory(gallery)
endif()

if(AETHER_BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

install(TARGETS aether_mcu
    EXPORT AetherUITargets
    ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
)

configure_package_config_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/cmake/AetherUIConfig.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/AetherUIConfig.cmake"
    INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/AetherUI"
)

write_basic_package_version_file(
    "${CMAKE_CURRENT_BINARY_DIR}/AetherUIConfigVersion.cmake"
    VERSION ${PROJECT_VERSION}
    COMPATIBILITY SameMajorVersion
)

install(FILES
    "${CMAKE_CURRENT_BINARY_DIR}/AetherUIConfig.cmake"
    "${CMAKE_CURRENT_BINARY_DIR}/AetherUIConfigVersion.cmake"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/AetherUI"
)

install(EXPORT AetherUITargets
    FILE AetherUITargets.cmake
    NAMESPACE AetherUI::
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/AetherUI"
)
