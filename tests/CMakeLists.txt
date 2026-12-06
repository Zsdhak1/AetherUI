qt_add_executable(tst_aether_core
    cpp/tst_aether_core.cpp
)

if(MSVC)
    target_compile_options(tst_aether_core PRIVATE /utf-8 /W4)
endif()

target_link_libraries(tst_aether_core
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::Test
        AetherUI::AetherUI
)

if(NOT AETHER_BUILD_SHARED)
    qt_import_qml_plugins(tst_aether_core)
endif()

add_test(NAME tst_aether_core COMMAND tst_aether_core)
if(WIN32)
    set_tests_properties(tst_aether_core PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QPA_FONTDIR=C:/Windows/Fonts"
    )
else()
    set_tests_properties(tst_aether_core PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
    )
endif()

qt_add_executable(tst_aether_qml
    qml/tst_main.cpp
)

if(MSVC)
    target_compile_options(tst_aether_qml PRIVATE /utf-8 /W4)
endif()

target_compile_definitions(tst_aether_qml PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml"
    AETHER_QML_IMPORT_DIR="${QT_QML_OUTPUT_DIRECTORY}"
)

target_link_libraries(tst_aether_qml
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickTest
        Qt6::Test
        AetherUI::AetherUI
)

if(NOT AETHER_BUILD_SHARED)
    qt_import_qml_plugins(tst_aether_qml)
endif()

add_test(NAME tst_aether_qml COMMAND tst_aether_qml -input "${CMAKE_CURRENT_SOURCE_DIR}/qml")
if(WIN32)
    set_tests_properties(tst_aether_qml PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QPA_FONTDIR=C:/Windows/Fonts;QT_QUICK_BACKEND=software;QML_IMPORT_PATH=${QT_QML_OUTPUT_DIRECTORY}"
    )
else()
    set_tests_properties(tst_aether_qml PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software;QML_IMPORT_PATH=${QT_QML_OUTPUT_DIRECTORY}"
    )
endif()

qt_add_executable(tst_aether_bench
    cpp/tst_aether_bench.cpp
)

if(MSVC)
    target_compile_options(tst_aether_bench PRIVATE /utf-8 /W4)
endif()

target_link_libraries(tst_aether_bench
    PRIVATE
        Qt6::Core
        Qt6::Gui
        AetherUI::AetherUI
)
