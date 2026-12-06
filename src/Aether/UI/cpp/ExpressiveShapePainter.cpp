#include "ExpressiveShapePainter.h"

#include <QtGui/QLinearGradient>
#include <QtGui/QPainter>
#include <QtGui/QPainterPath>
#include <QtGui/QPen>

#include <algorithm>
#include <cmath>

namespace aether {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kTwoPi = 2.0 * kPi;
constexpr int kContourSamples = 144;
constexpr int kGlowLayers = 10;

bool approxEqual(double a, double b) noexcept
{
    return std::abs(a - b) <= 1e-9 * std::max({1.0, std::abs(a), std::abs(b)});
}

double shapeBaseRadius(int shapeType, double theta) noexcept
{
    switch (shapeType) {
    case ExpressiveShapeType::Circle:
        return 0.94;
    case ExpressiveShapeType::Squircle: {
        const double c = std::abs(std::cos(theta));
        const double s = std::abs(std::sin(theta));
        const double norm = std::pow(std::pow(c, 4.2) + std::pow(s, 4.2), 1.0 / 4.2);
        return (norm > 1e-5) ? (0.92 / norm) : 0.92;
    }
    case ExpressiveShapeType::Cookie4:
        return 0.87 + 0.11 * std::cos(4.0 * (theta - kPi * 0.25));
    case ExpressiveShapeType::Cookie7:
        return 0.91 + 0.085 * std::cos(7.0 * theta);
    case ExpressiveShapeType::Cookie9:
        return 0.915 + 0.075 * std::cos(9.0 * theta);
    case ExpressiveShapeType::Cookie12:
        return 0.93 + 0.060 * std::cos(12.0 * theta);
    case ExpressiveShapeType::Clover:
        return 0.80 + 0.19 * std::cos(4.0 * (theta - kPi * 0.25));
    case ExpressiveShapeType::SoftBurst:
        return 0.86 + 0.13 * std::cos(8.0 * theta);
    default:
        return 0.94;
    }
}

QPainterPath buildContourPath(double cx,
                              double cy,
                              double rx,
                              double ry,
                              double extraRadiusPx,
                              double rotRad,
                              int fromShape,
                              int toShape,
                              double morphProgress,
                              double amplitudeScale)
{
    QPainterPath path;
    for (int i = 0; i < kContourSamples; ++i) {
        const double localTheta = (static_cast<double>(i) / static_cast<double>(kContourSamples)) * kTwoPi;
        const double rFrom = shapeBaseRadius(fromShape, localTheta);
        const double rTo = shapeBaseRadius(toShape, localTheta);
        const double blended = rFrom + (rTo - rFrom) * morphProgress;
        const double rNorm = std::max(0.15, 0.90 + (blended - 0.90) * amplitudeScale);
        const double worldTheta = localTheta + rotRad;
        const double px = cx + (rx * rNorm + extraRadiusPx) * std::cos(worldTheta);
        const double py = cy + (ry * rNorm + extraRadiusPx) * std::sin(worldTheta);
        if (i == 0)
            path.moveTo(px, py);
        else
            path.lineTo(px, py);
    }
    path.closeSubpath();
    return path;
}

} // namespace

ExpressiveShapePainter::ExpressiveShapePainter(QQuickItem* parent)
    : QQuickPaintedItem(parent)
{
    setAntialiasing(true);
    setOpaquePainting(false);
    setRenderTarget(QQuickPaintedItem::Image);
}

void ExpressiveShapePainter::setShape(int value)
{
    if (m_shape == value)
        return;
    m_shape = value;
    Q_EMIT shapeChanged();
    update();
}

void ExpressiveShapePainter::setFromShape(int value)
{
    if (m_fromShape == value)
        return;
    m_fromShape = value;
    Q_EMIT fromShapeChanged();
    update();
}

void ExpressiveShapePainter::setMorphProgress(double value)
{
    if (approxEqual(m_morphProgress, value))
        return;
    m_morphProgress = value;
    Q_EMIT morphProgressChanged();
    update();
}

void ExpressiveShapePainter::setShapeRotation(double value)
{
    if (approxEqual(m_shapeRotation, value))
        return;
    m_shapeRotation = value;
    Q_EMIT shapeRotationChanged();
    update();
}

void ExpressiveShapePainter::setAmplitudeScale(double value)
{
    if (approxEqual(m_amplitudeScale, value))
        return;
    m_amplitudeScale = value;
    Q_EMIT amplitudeScaleChanged();
    update();
}

void ExpressiveShapePainter::setContentInset(double value)
{
    const double clamped = std::max(0.0, value);
    if (approxEqual(m_contentInset, clamped))
        return;
    m_contentInset = clamped;
    Q_EMIT contentInsetChanged();
    update();
}

void ExpressiveShapePainter::setFillColor(const QColor& value)
{
    if (m_fillColor == value)
        return;
    m_fillColor = value;
    Q_EMIT fillColorChanged();
    update();
}

void ExpressiveShapePainter::setStrokeColor(const QColor& value)
{
    if (m_strokeColor == value)
        return;
    m_strokeColor = value;
    Q_EMIT strokeColorChanged();
    update();
}

void ExpressiveShapePainter::setStrokeWidth(double value)
{
    const double clamped = std::max(0.0, value);
    if (approxEqual(m_strokeWidth, clamped))
        return;
    m_strokeWidth = clamped;
    Q_EMIT strokeWidthChanged();
    update();
}

void ExpressiveShapePainter::setGlowEnabled(bool value)
{
    if (m_glowEnabled == value)
        return;
    m_glowEnabled = value;
    Q_EMIT glowEnabledChanged();
    update();
}

void ExpressiveShapePainter::setGlowColor(const QColor& value)
{
    if (m_glowColor == value)
        return;
    m_glowColor = value;
    Q_EMIT glowColorChanged();
    update();
}

void ExpressiveShapePainter::setGlowRadius(double value)
{
    const double clamped = std::max(0.0, value);
    if (approxEqual(m_glowRadius, clamped))
        return;
    m_glowRadius = clamped;
    Q_EMIT glowRadiusChanged();
    update();
}

void ExpressiveShapePainter::setGlowOpacity(double value)
{
    const double clamped = std::clamp(value, 0.0, 1.0);
    if (approxEqual(m_glowOpacity, clamped))
        return;
    m_glowOpacity = clamped;
    Q_EMIT glowOpacityChanged();
    update();
}

void ExpressiveShapePainter::setOverlayColor(const QColor& value)
{
    if (m_overlayColor == value)
        return;
    m_overlayColor = value;
    Q_EMIT overlayColorChanged();
    update();
}

void ExpressiveShapePainter::setOverlayOpacity(double value)
{
    const double clamped = std::clamp(value, 0.0, 1.0);
    if (approxEqual(m_overlayOpacity, clamped))
        return;
    m_overlayOpacity = clamped;
    Q_EMIT overlayOpacityChanged();
    update();
}

void ExpressiveShapePainter::setTopSpecularEnabled(bool value)
{
    if (m_topSpecularEnabled == value)
        return;
    m_topSpecularEnabled = value;
    Q_EMIT topSpecularEnabledChanged();
    update();
}

void ExpressiveShapePainter::setTopSpecularOpacity(double value)
{
    const double clamped = std::clamp(value, 0.0, 1.0);
    if (approxEqual(m_topSpecularOpacity, clamped))
        return;
    m_topSpecularOpacity = clamped;
    Q_EMIT topSpecularOpacityChanged();
    update();
}

double ExpressiveShapePainter::effectiveRadiusAt(double theta) const noexcept
{
    const double rFrom = shapeBaseRadius(m_fromShape, theta);
    const double rTo = shapeBaseRadius(m_shape, theta);
    const double blended = rFrom + (rTo - rFrom) * m_morphProgress;
    return std::max(0.15, 0.90 + (blended - 0.90) * m_amplitudeScale);
}

bool ExpressiveShapePainter::containsShapePoint(double x, double y) const
{
    const double rx = (width() - 2.0 * m_contentInset) * 0.5;
    const double ry = (height() - 2.0 * m_contentInset) * 0.5;
    if (rx <= 0.5 || ry <= 0.5)
        return false;

    const double cx = width() * 0.5;
    const double cy = height() * 0.5;
    const double dx = (x - cx) / rx;
    const double dy = (y - cy) / ry;
    const double distNorm = std::hypot(dx, dy);
    if (distNorm <= 0.0001)
        return true;

    const double rotRad = m_shapeRotation * (kPi / 180.0);
    const double worldTheta = std::atan2(dy, dx);
    const double localTheta = worldTheta - rotRad;
    return distNorm <= effectiveRadiusAt(localTheta);
}

void ExpressiveShapePainter::paint(QPainter* painter)
{
    if (!painter)
        return;

    const double w = width();
    const double h = height();
    if (w <= 1.0 || h <= 1.0)
        return;

    const double strokeInset = (m_strokeWidth > 0.0 && m_strokeColor.alpha() > 0) ? (m_strokeWidth * 0.5) : 0.0;
    const double rx = (w - 2.0 * m_contentInset) * 0.5 - strokeInset;
    const double ry = (h - 2.0 * m_contentInset) * 0.5 - strokeInset;
    if (rx <= 0.5 || ry <= 0.5)
        return;

    const double cx = w * 0.5;
    const double cy = h * 0.5;
    const double rotRad = m_shapeRotation * (kPi / 180.0);

    painter->setRenderHint(QPainter::Antialiasing, true);

    if (m_glowEnabled && m_glowOpacity > 0.005 && m_glowRadius > 0.5 && m_glowColor.alpha() > 0) {
        const double maxGlow = std::min(m_glowRadius, std::max(0.0, m_contentInset - 1.0));
        if (maxGlow > 0.5) {
            painter->setPen(Qt::NoPen);
            for (int layer = kGlowLayers; layer >= 1; --layer) {
                const double t = static_cast<double>(layer) / static_cast<double>(kGlowLayers);
                const double expandPx = maxGlow * t;
                const double falloff = std::exp(-3.0 * t * t);
                const double alpha = std::clamp(m_glowOpacity * 0.22 * falloff, 0.0, 1.0);
                if (alpha <= 0.002)
                    continue;
                QColor c = m_glowColor;
                c.setAlphaF(c.alphaF() * alpha);
                const QPainterPath glowPath = buildContourPath(
                    cx, cy, rx, ry, expandPx, rotRad,
                    m_fromShape, m_shape, m_morphProgress, m_amplitudeScale);
                painter->setBrush(c);
                painter->drawPath(glowPath);
            }
        }
    }

    const QPainterPath mainPath = buildContourPath(
        cx, cy, rx, ry, 0.0, rotRad,
        m_fromShape, m_shape, m_morphProgress, m_amplitudeScale);

    if (m_fillColor.alpha() > 0) {
        painter->setPen(Qt::NoPen);
        painter->setBrush(m_fillColor);
        painter->drawPath(mainPath);
    }

    if (m_overlayOpacity > 0.004 && m_overlayColor.alpha() > 0) {
        QColor ov = m_overlayColor;
        ov.setAlphaF(ov.alphaF() * m_overlayOpacity);
        painter->save();
        painter->setClipPath(mainPath);
        painter->fillRect(mainPath.boundingRect(), ov);
        painter->restore();
    }

    if (m_topSpecularEnabled && m_topSpecularOpacity > 0.004) {
        const QRectF bounds = mainPath.boundingRect();
        QLinearGradient grad(bounds.center().x(), bounds.top(),
                           bounds.center().x(), bounds.top() + bounds.height() * 0.42);
        QColor topC(255, 255, 255);
        topC.setAlphaF(std::clamp(0.30 * m_topSpecularOpacity, 0.0, 1.0));
        QColor midC(255, 255, 255, 0);
        grad.setColorAt(0.0, topC);
        grad.setColorAt(1.0, midC);
        painter->save();
        painter->setClipPath(mainPath);
        painter->fillRect(bounds, grad);
        painter->restore();
    }

    if (m_strokeWidth > 0.0 && m_strokeColor.alpha() > 0) {
        QPen pen(m_strokeColor, m_strokeWidth, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin);
        painter->setBrush(Qt::NoBrush);
        painter->setPen(pen);
        painter->drawPath(mainPath);
    }
}

} // namespace aether
