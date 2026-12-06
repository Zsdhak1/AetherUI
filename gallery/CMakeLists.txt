qt_add_executable(AetherGallery
    main.cpp
)

qt_add_resources(AetherGallery "gallery_qml"
    PREFIX /gallery
    FILES
        main.qml
        GallerySection.qml
        GalleryPageScaffold.qml
        pages/FoundationsPage.qml
        pages/ActionsPage.qml
        pages/CommunicationPage.qml
        pages/ContainmentPage.qml
        pages/NavigationPage.qml
        pages/SelectionPage.qml
        pages/TextInputsPage.qml
)

set_target_properties(AetherGallery PROPERTIES
    AUTOMOC ON
    WIN32_EXECUTABLE OFF
)

if(MSVC)
    target_compile_options(AetherGallery PRIVATE /utf-8 /W4)
endif()

target_link_libraries(AetherGallery
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        AetherUI::AetherUI
)

if(NOT AETHER_BUILD_SHARED)
    qt_import_qml_plugins(AetherGallery)
endif()

if(QT_QML_OUTPUT_DIRECTORY)
    target_compile_definitions(AetherGallery PRIVATE
        AETHER_QML_IMPORT_DIR="${QT_QML_OUTPUT_DIRECTORY}"
    )
endif()

if(WIN32 AND AETHER_INSTALL_GALLERY)
    qt_generate_deploy_qml_app_script(
        TARGET AetherGallery
        OUTPUT_SCRIPT _aether_gallery_deploy
        NO_UNSUPPORTED_PLATFORM_ERROR
    )
    install(TARGETS AetherGallery RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}")
    install(SCRIPT "${_aether_gallery_deploy}")
endif()
