#include "ThemeMetrics.h"

namespace aether {

namespace {

struct DensityMetricsRow
{
    int controlHeight;
    int smallControlHeight;
    int touchTargetMin;
    int rowHeight;
    int menuItemHeight;
    int menuPaddingH;
    int toolbarHeight;
    int railCollapsedWidth;
    int railExpandedWidth;
    int formPaddingH;
    int iconSizeButton;
    int iconSizeNav;
};

constexpr DensityMetricsRow kCompactMetrics{
    28, 24, 28, 28, 26, 10, 40, 52, 208, 8, 16, 18
};

constexpr DensityMetricsRow kStandardMetrics{
    34, 28, 34, 36, 32, 12, 48, 60, 240, 12, 18, 20
};

constexpr DensityMetricsRow kTouchMetrics{
    44, 36, 44, 48, 42, 16, 56, 72, 264, 16, 20, 24
};

const DensityMetricsRow& rowForDensity(Density::Level level) noexcept
{
    switch (level) {
    case Density::Compact:
        return kCompactMetrics;
    case Density::Standard:
        return kStandardMetrics;
    case Density::Touch:
        return kTouchMetrics;
    }
    return kStandardMetrics;
}

} // namespace

ThemeMetrics::ThemeMetrics(QObject* parent)
    : QObject(parent)
{
    loadTableForDensity(m_density);
}

void ThemeMetrics::applyDensity(Density::Level level)
{
    if (level == m_density) {
        return;
    }
    m_density = level;
    loadTableForDensity(level);
    emit changed();
}

void ThemeMetrics::loadTableForDensity(Density::Level level) noexcept
{
    const DensityMetricsRow& row = rowForDensity(level);
    m_controlHeight = row.controlHeight;
    m_smallControlHeight = row.smallControlHeight;
    m_touchTargetMin = row.touchTargetMin;
    m_rowHeight = row.rowHeight;
    m_menuItemHeight = row.menuItemHeight;
    m_menuPaddingH = row.menuPaddingH;
    m_toolbarHeight = row.toolbarHeight;
    m_railCollapsedWidth = row.railCollapsedWidth;
    m_railExpandedWidth = row.railExpandedWidth;
    m_formPaddingH = row.formPaddingH;
    m_iconSizeButton = row.iconSizeButton;
    m_iconSizeNav = row.iconSizeNav;
}

} // namespace aether
