#pragma once

#include "AetherUIExport.h"
#include "Enums.h"

#include <QtGui/QColor>

namespace aether {

class ColorPalette;

class AETHER_UI_EXPORT PaletteEngine
{
public:
    static double contrastRatio(const QColor& fg, const QColor& bg);

    static void populate(ColorPalette& out,
                         const QColor& seedColor,
                         bool isDark,
                         SchemeVariant::Variant variant,
                         double contrastLevel);
};

} // namespace aether
