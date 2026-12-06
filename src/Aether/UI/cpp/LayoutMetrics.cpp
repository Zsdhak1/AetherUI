#include "LayoutMetrics.h"

#include <algorithm>
#include <cmath>

namespace aether {

LayoutMetrics::LayoutMetrics(QObject* parent)
    : QObject(parent)
{
}

WindowSizeClass::SizeClass LayoutMetrics::classifyWidth(double width) noexcept
{
    if (width < 600.0) {
        return WindowSizeClass::Compact;
    }
    if (width < 840.0) {
        return WindowSizeClass::Medium;
    }
    if (width < 1200.0) {
        return WindowSizeClass::Expanded;
    }
    if (width < 1600.0) {
        return WindowSizeClass::Large;
    }
    return WindowSizeClass::ExtraLarge;
}

int LayoutMetrics::recommendedMaxContentWidth(WindowSizeClass::SizeClass sc) noexcept
{
    switch (sc) {
    case WindowSizeClass::Compact:
    case WindowSizeClass::Medium:
        return 0;
    case WindowSizeClass::Expanded:
        return 960;
    case WindowSizeClass::Large:
        return 1080;
    case WindowSizeClass::ExtraLarge:
        return 1160;
    }
    return 1080;
}

void LayoutMetrics::setViewportWidth(double width)
{
    const double clamped = std::max(0.0, width);
    if (std::abs(clamped - m_viewportWidth) < 1e-6) {
        return;
    }
    const auto prevClass = sizeClass();
    const bool prevPortrait = isPortrait();
    m_viewportWidth = clamped;
    emit viewportWidthChanged();
    if (sizeClass() != prevClass) {
        emit sizeClassChanged();
    }
    if (isPortrait() != prevPortrait) {
        emit orientationChanged();
    }
}

void LayoutMetrics::setViewportHeight(double height)
{
    const double clamped = std::max(0.0, height);
    if (std::abs(clamped - m_viewportHeight) < 1e-6) {
        return;
    }
    const bool prevPortrait = isPortrait();
    m_viewportHeight = clamped;
    emit viewportHeightChanged();
    if (isPortrait() != prevPortrait) {
        emit orientationChanged();
    }
}

int LayoutMetrics::gridColumns() const noexcept
{
    switch (sizeClass()) {
    case WindowSizeClass::Compact:
        return 4;
    case WindowSizeClass::Medium:
        return 8;
    case WindowSizeClass::Expanded:
    case WindowSizeClass::Large:
    case WindowSizeClass::ExtraLarge:
        return 12;
    }
    return 12;
}

int LayoutMetrics::pageMargin() const noexcept
{
    return sizeClass() == WindowSizeClass::Compact ? 16 : 24;
}

int LayoutMetrics::gutter() const noexcept
{
    switch (sizeClass()) {
    case WindowSizeClass::Compact:
        return 8;
    case WindowSizeClass::Medium:
    case WindowSizeClass::Expanded:
        return 16;
    case WindowSizeClass::Large:
    case WindowSizeClass::ExtraLarge:
        return 24;
    }
    return 16;
}

int LayoutMetrics::maxContentWidth() const noexcept
{
    return recommendedMaxContentWidth(sizeClass());
}

void LayoutMetrics::setSafeAreaTop(double top)
{
    const double clamped = std::max(0.0, top);
    if (std::abs(clamped - m_safeAreaTop) < 1e-6) {
        return;
    }
    m_safeAreaTop = clamped;
    emit safeAreaChanged();
}

void LayoutMetrics::setSafeAreaBottom(double bottom)
{
    const double clamped = std::max(0.0, bottom);
    if (std::abs(clamped - m_safeAreaBottom) < 1e-6) {
        return;
    }
    const double prevEffective = effectiveBottomInset();
    m_safeAreaBottom = clamped;
    emit safeAreaChanged();
    if (std::abs(effectiveBottomInset() - prevEffective) >= 1e-6) {
        emit effectiveBottomInsetChanged();
    }
}

void LayoutMetrics::setSafeAreaLeft(double left)
{
    const double clamped = std::max(0.0, left);
    if (std::abs(clamped - m_safeAreaLeft) < 1e-6) {
        return;
    }
    m_safeAreaLeft = clamped;
    emit safeAreaChanged();
}

void LayoutMetrics::setSafeAreaRight(double right)
{
    const double clamped = std::max(0.0, right);
    if (std::abs(clamped - m_safeAreaRight) < 1e-6) {
        return;
    }
    m_safeAreaRight = clamped;
    emit safeAreaChanged();
}

void LayoutMetrics::setKeyboardHeight(double height)
{
    const double clamped = std::max(0.0, height);
    if (std::abs(clamped - m_keyboardHeight) < 1e-6) {
        return;
    }
    const double prevEffective = effectiveBottomInset();
    m_keyboardHeight = clamped;
    emit keyboardChanged();
    if (std::abs(effectiveBottomInset() - prevEffective) >= 1e-6) {
        emit effectiveBottomInsetChanged();
    }
}

double LayoutMetrics::effectiveBottomInset() const noexcept
{
    return std::max(m_safeAreaBottom, m_keyboardHeight);
}

QString LayoutMetrics::sizeClassName() const
{
    switch (sizeClass()) {
    case WindowSizeClass::Compact:
        return QStringLiteral("Compact");
    case WindowSizeClass::Medium:
        return QStringLiteral("Medium");
    case WindowSizeClass::Expanded:
        return QStringLiteral("Expanded");
    case WindowSizeClass::Large:
        return QStringLiteral("Large");
    case WindowSizeClass::ExtraLarge:
        return QStringLiteral("ExtraLarge");
    }
    return QStringLiteral("Large");
}

} // namespace aether
