#pragma once

#include "AetherUIExport.h"
#include "IconCodepoints.h"

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtQml/qqmlregistration.h>

namespace aether {

namespace ThemeMode {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Mode {
    System = 0,
    Light = 1,
    Dark = 2
};
Q_ENUM_NS(Mode)
} // namespace ThemeMode

namespace SchemeVariant {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Variant {
    TonalSpot = 0,
    Neutral,
    Content,
    Expressive,
    Fidelity,
    Vibrant,
    Monochrome,
    Rainbow,
    FruitSalad
};
Q_ENUM_NS(Variant)
} // namespace SchemeVariant

namespace Density {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Level {
    Compact = 0,
    Standard = 1,
    Touch = 2
};
Q_ENUM_NS(Level)
} // namespace Density

namespace ControlSize {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Size {
    Small = 0,
    Standard = 1,
    Large = 2
};
Q_ENUM_NS(Size)
} // namespace ControlSize

namespace Tone {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Type {
    Neutral = 0,
    Primary,
    Info,
    Success,
    Warning,
    Danger
};
Q_ENUM_NS(Type)
} // namespace Tone

namespace ButtonVariant {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Variant {
    Filled = 0,
    Tonal,
    Outlined,
    Text,
    Elevated
};
Q_ENUM_NS(Variant)
} // namespace ButtonVariant

namespace CardVariant {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Variant {
    Elevated = 0,
    Filled,
    Outlined
};
Q_ENUM_NS(Variant)
} // namespace CardVariant

namespace PickerMode {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Mode {
    Date = 0,
    Time = 1,
    DateTime = 2
};
Q_ENUM_NS(Mode)
} // namespace PickerMode

namespace OverlayZ {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Layer {
    Drawer = 100,
    Dialog = 200,
    Popover = 300,
    Menu = 400,
    CommandPalette = 500,
    Toast = 600,
    Tooltip = 700
};
Q_ENUM_NS(Layer)
} // namespace OverlayZ

namespace PopoverEdge {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Edge {
    Auto = 0,
    Top,
    Bottom,
    Left,
    Right
};
Q_ENUM_NS(Edge)
} // namespace PopoverEdge

namespace WindowBackdrop {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Mode {
    None = 0,
    Mica,
    Acrylic,
    Vibrancy
};
Q_ENUM_NS(Mode)
} // namespace WindowBackdrop

namespace TableSelectionMode {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Mode {
    None = 0,
    SingleRow,
    MultiRow
};
Q_ENUM_NS(Mode)
} // namespace TableSelectionMode

namespace ColorSpace {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Space {
    HSV = 0,
    HCT,
    RGB
};
Q_ENUM_NS(Space)
} // namespace ColorSpace

namespace SkeletonVariant {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Variant {
    Text = 0,
    Rect,
    Circle
};
Q_ENUM_NS(Variant)
} // namespace SkeletonVariant

namespace ExpressiveShapeType {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Type {
    Circle = 0,
    Squircle = 1,
    Cookie4 = 2,
    Cookie7 = 3,
    Cookie9 = 4,
    Cookie12 = 5,
    Clover = 6,
    SoftBurst = 7
};
Q_ENUM_NS(Type)
} // namespace ExpressiveShapeType

namespace WindowSizeClass {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum SizeClass {
    Compact = 0,
    Medium = 1,
    Expanded = 2,
    Large = 3,
    ExtraLarge = 4
};
Q_ENUM_NS(SizeClass)
} // namespace WindowSizeClass

namespace InputModality {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Modality {
    Mouse = 0,
    Touch = 1,
    Pen = 2
};
Q_ENUM_NS(Modality)
} // namespace InputModality

namespace HapticStyle {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Style {
    Light = 0,
    Selection = 1,
    Impact = 2,
    Success = 3,
    Warning = 4,
    Error = 5
};
Q_ENUM_NS(Style)
} // namespace HapticStyle

namespace NavigationBarLabelBehavior {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Behavior {
    AlwaysShow = 0,
    SelectedOnly = 1,
    Hide = 2
};
Q_ENUM_NS(Behavior)
} // namespace NavigationBarLabelBehavior

namespace NavigationBarVariant {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Variant {
    Docked = 0,
    Floating = 1
};
Q_ENUM_NS(Variant)
} // namespace NavigationBarVariant

namespace TopAppBarVariant {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Variant {
    Small = 0,
    CenterAligned = 1,
    Medium = 2,
    Large = 3
};
Q_ENUM_NS(Variant)
} // namespace TopAppBarVariant

namespace BottomSheetDetent {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Detent {
    Peek = 0,
    Half = 1,
    Full = 2
};
Q_ENUM_NS(Detent)
} // namespace BottomSheetDetent

namespace FabSize {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Size {
    Small = 0,
    Standard = 1,
    Large = 2
};
Q_ENUM_NS(Size)
} // namespace FabSize

#define AETHER_ENUM_ENTRY(Pascal, Snake, Code) Pascal = Code,
namespace IconName {
Q_NAMESPACE_EXPORT(AETHER_UI_EXPORT)
QML_ELEMENT
enum Icon {
    None = 0,
    AETHER_ICON_LIST(AETHER_ENUM_ENTRY)
};
Q_ENUM_NS(Icon)
} // namespace IconName
#undef AETHER_ENUM_ENTRY

AETHER_UI_EXPORT QString iconGlyphFromCode(int iconName);
AETHER_UI_EXPORT QString iconGlyphFromName(const QString& name);

} // namespace aether
