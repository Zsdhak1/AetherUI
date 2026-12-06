#include "Enums.h"

#include <QtCore/QHash>

namespace aether {

namespace {

const QHash<QString, char32_t>& iconNameTable()
{
    static const QHash<QString, char32_t> table = [] {
        QHash<QString, char32_t> map;
#define AETHER_INSERT_ICON(Pascal, Snake, Code) \
        map.insert(QStringLiteral(Snake), static_cast<char32_t>(Code)); \
        map.insert(QStringLiteral(#Pascal), static_cast<char32_t>(Code));
        AETHER_ICON_LIST(AETHER_INSERT_ICON)
#undef AETHER_INSERT_ICON
        return map;
    }();
    return table;
}

} // namespace

QString iconGlyphFromCode(int iconName)
{
    if (iconName <= 0 || iconName > 0x10FFFF) {
        return {};
    }
    if (iconName >= 0xD800 && iconName <= 0xDFFF) {
        return {};
    }
    const char32_t cp = static_cast<char32_t>(iconName);
    return QString::fromUcs4(&cp, 1);
}

QString iconGlyphFromName(const QString& name)
{
    if (name.isEmpty()) {
        return {};
    }
    const auto& table = iconNameTable();
    auto it = table.constFind(name);
    if (it == table.cend()) {
        it = table.constFind(name.toLower());
    }
    if (it == table.cend()) {
        return {};
    }
    const char32_t cp = it.value();
    return QString::fromUcs4(&cp, 1);
}

} // namespace aether
