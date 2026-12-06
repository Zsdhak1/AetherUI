if(AETHER_BUILD_SHARED)
    qt_add_library(AetherUILib SHARED)
else()
    qt_add_library(AetherUILib STATIC)
endif()

qt_add_qml_module(AetherUILib
    URI Aether.UI
    VERSION 1.0
    RESOURCE_PREFIX /qt/qml
    OUTPUT_TARGETS _aether_ui_targets
    SOURCES
        cpp/AetherUIExport.h
        cpp/Enums.h
        cpp/Enums.cpp
        cpp/IconCodepoints.h
        cpp/FontRegistry.h
        cpp/FontRegistry.cpp
        cpp/ColorPalette.h
        cpp/ColorPalette.cpp
        cpp/PaletteEngine.h
        cpp/PaletteEngine.cpp
        cpp/ThemeMetrics.h
        cpp/ThemeMetrics.cpp
        cpp/Theme.h
        cpp/Theme.cpp
        cpp/ThemeScope.h
        cpp/ThemeScope.cpp
        cpp/SpringSolver.h
        cpp/SpringSolver.cpp
        cpp/SpringBehavior.h
        cpp/SpringBehavior.cpp
        cpp/LinearProgressPainter.h
        cpp/LinearProgressPainter.cpp
        cpp/CircularProgressPainter.h
        cpp/CircularProgressPainter.cpp
        cpp/DoubleSpinHelper.h
        cpp/DoubleSpinHelper.cpp
        cpp/ToastQueueModel.h
        cpp/ToastQueueModel.cpp
        cpp/WindowChrome.h
        cpp/WindowChrome.cpp
        cpp/SortFilterProxyModel.h
        cpp/SortFilterProxyModel.cpp
        cpp/CommandModel.h
        cpp/CommandModel.cpp
        cpp/StandardTreeModel.h
        cpp/StandardTreeModel.cpp
        cpp/ColorMath.h
        cpp/ColorMath.cpp
        cpp/KeySequenceCapture.h
        cpp/KeySequenceCapture.cpp
        cpp/ExpressiveShapePainter.h
        cpp/ExpressiveShapePainter.cpp
        cpp/LayoutMetrics.h
        cpp/LayoutMetrics.cpp
        cpp/Haptics.h
        cpp/Haptics.cpp
        cpp/ViewportActivity.h
        cpp/ViewportActivity.cpp
    QML_FILES
        qml/core/Text.qml
        qml/core/Icon.qml
        qml/core/StateLayer.qml
        qml/core/FocusRing.qml
        qml/core/ElevationShadow.qml
        qml/core/ExpressiveShape.qml
        qml/core/TouchHitArea.qml
        qml/controls/BusyIndicator.qml
        qml/controls/ProgressBar.qml
        qml/controls/Tag.qml
        qml/controls/Button.qml
        qml/controls/IconButton.qml
        qml/controls/CheckBox.qml
        qml/controls/RadioButton.qml
        qml/controls/Switch.qml
        qml/controls/Slider.qml
        qml/controls/TextField.qml
        qml/controls/TextArea.qml
        qml/controls/SegmentedControl.qml
        qml/controls/Divider.qml
        qml/controls/Badge.qml
        qml/controls/Tooltip.qml
        qml/controls/Popover.qml
        qml/controls/Popconfirm.qml
        qml/controls/OverlayHost.qml
        qml/controls/Card.qml
        qml/controls/FormField.qml
        qml/controls/ToastBanner.qml
        qml/controls/ToastManager.qml
        qml/controls/InlineAlert.qml
        qml/controls/SpinBox.qml
        qml/controls/DoubleSpinBox.qml
        qml/controls/ComboBox.qml
        qml/controls/DateTimePicker.qml
        qml/controls/MenuItem.qml
        qml/controls/MenuSeparator.qml
        qml/controls/MenuSectionHeader.qml
        qml/controls/Menu.qml
        qml/controls/Dialog.qml
        qml/controls/Expander.qml
        qml/controls/Accordion.qml
        qml/controls/TitleBar.qml
        qml/controls/Window.qml
        qml/controls/ScrollBar.qml
        qml/controls/ScrollView.qml
        qml/controls/ListItem.qml
        qml/controls/TabButton.qml
        qml/controls/TabBar.qml
        qml/controls/NavigationRail.qml
        qml/controls/Drawer.qml
        qml/controls/SplitView.qml
        qml/controls/DataTable.qml
        qml/controls/AppShell.qml
        qml/controls/Kbd.qml
        qml/controls/CommandPalette.qml
        qml/controls/TreeViewDelegate.qml
        qml/controls/TreeView.qml
        qml/controls/BreadcrumbBar.qml
        qml/controls/RangeSlider.qml
        qml/controls/ColorPicker.qml
        qml/controls/ColorWell.qml
        qml/controls/KeySequenceInput.qml
        qml/controls/EmptyState.qml
        qml/controls/Skeleton.qml
        qml/controls/SplitButton.qml
        qml/controls/ToolBar.qml
        qml/controls/SettingRow.qml
        qml/controls/SettingGroup.qml
        qml/controls/DropZone.qml
        qml/controls/ExpressiveButton.qml
        qml/controls/NavigationBar.qml
        qml/controls/TopAppBar.qml
        qml/controls/PageStack.qml
        qml/controls/BottomSheet.qml
        qml/controls/ActionSheet.qml
        qml/controls/Fab.qml
        qml/controls/ExtendedFab.qml
        qml/controls/FabMenu.qml
        qml/controls/PullToRefresh.qml
        qml/controls/SwipeListItem.qml
        qml/controls/WheelPicker.qml
        qml/controls/PageIndicator.qml
        qml/controls/Carousel.qml
        qml/controls/PinchZoomView.qml
        qml/controls/ResponsiveGrid.qml
        qml/controls/ListDetailPane.qml
    RESOURCES
        assets/MaterialSymbolsRounded-Subset.ttf
        assets/MaterialSymbolsRounded-Filled-Subset.ttf
        assets/rounded_shadow.frag.qsb
        assets/linear_progress.frag.qsb
        assets/circular_progress.frag.qsb
        assets/expressive_shape.frag.qsb
        assets/dashed_border.frag.qsb
        assets/checker_light.png
        assets/checker_dark.png
        assets/specular_glow.png
    DEPENDENCIES
        QtQuick
        QtQuick.Templates
        QtQuick.Layouts
    IMPORTS
        TARGET AetherUIImplLib
    OPTIONAL_IMPORTS
        QtQuick.Effects
        QtQuick.Shapes
        QtQuick.VectorImage
        QtQuick.Dialogs
)

if(AETHER_BUILD_SHARED)
    target_compile_definitions(AetherUILib PRIVATE AETHER_UI_BUILDING_LIB)
else()
    target_compile_definitions(AetherUILib PUBLIC AETHER_UI_STATIC)
endif()

target_include_directories(AetherUILib
    PUBLIC
        "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/cpp>"
        "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/AetherUI>"
)

if(MSVC)
    target_compile_options(AetherUILib PRIVATE /utf-8 /W4)
endif()

target_link_libraries(AetherUILib
    PUBLIC
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::QuickTemplates2
        Qt6::QuickLayouts
        Qt6::QuickDialogs2
    PRIVATE
        aether_mcu
)

# Acyclic facade target: consumers only link AetherUI::AetherUI in both STATIC and SHARED builds
add_library(AetherUI INTERFACE)
add_library(AetherUI::AetherUI ALIAS AetherUI)
target_link_libraries(AetherUI INTERFACE AetherUILib AetherUIImplLib)
if(NOT AETHER_BUILD_SHARED)
    target_link_libraries(AetherUI INTERFACE AetherUILibplugin AetherUIImplLibplugin)
endif()

include(GNUInstallDirs)
install(TARGETS AetherUILib AetherUI ${_aether_ui_targets}
    EXPORT AetherUITargets
    RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
    LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    OBJECTS DESTINATION "${CMAKE_INSTALL_LIBDIR}/objects"
)
install(TARGETS AetherUILibplugin
    EXPORT AetherUITargets
    RUNTIME DESTINATION "${CMAKE_INSTALL_LIBDIR}/qml/Aether/UI"
    LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}/qml/Aether/UI"
    ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
)
qt_query_qml_module(AetherUILib
    QMLDIR _aether_ui_qmldir
    TYPEINFO _aether_ui_typeinfo
)
install(FILES
    "${_aether_ui_qmldir}"
    "${_aether_ui_typeinfo}"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/qml/Aether/UI"
)

install(DIRECTORY cpp/
    DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/AetherUI"
    FILES_MATCHING PATTERN "*.h"
)
