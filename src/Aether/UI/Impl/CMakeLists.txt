if(AETHER_BUILD_SHARED)
    qt_add_library(AetherUIImplLib SHARED)
else()
    qt_add_library(AetherUIImplLib STATIC)
endif()

qt_add_qml_module(AetherUIImplLib
    URI Aether.UI.Impl
    VERSION 1.0
    RESOURCE_PREFIX /qt/qml
    OUTPUT_TARGETS _aether_ui_impl_targets
    QML_FILES
        qml/SoftwareShadowFallback.qml
    DEPENDENCIES
        QtQuick
)

if(MSVC)
    target_compile_options(AetherUIImplLib PRIVATE /utf-8 /W4)
endif()

target_link_libraries(AetherUIImplLib
    PUBLIC
        Qt6::Core
        Qt6::Quick
)

include(GNUInstallDirs)
install(TARGETS AetherUIImplLib ${_aether_ui_impl_targets}
    EXPORT AetherUITargets
    RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
    LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    OBJECTS DESTINATION "${CMAKE_INSTALL_LIBDIR}/objects"
)
install(TARGETS AetherUIImplLibplugin
    EXPORT AetherUITargets
    RUNTIME DESTINATION "${CMAKE_INSTALL_LIBDIR}/qml/Aether/UI/Impl"
    LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}/qml/Aether/UI/Impl"
    ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
)
qt_query_qml_module(AetherUIImplLib
    QMLDIR _aether_ui_impl_qmldir
    TYPEINFO _aether_ui_impl_typeinfo
)
install(FILES
    "${_aether_ui_impl_qmldir}"
    "${_aether_ui_impl_typeinfo}"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/qml/Aether/UI/Impl"
)
