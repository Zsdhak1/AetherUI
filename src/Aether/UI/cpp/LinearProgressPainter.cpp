#include "LinearProgressPainter.h"

#include <QtGui/QLinearGradient>
#include <QtGui/QPainter>
#include <QtGui/QPainterPath>
#include <QtGui/QPen>

#include <algorithm>
#include <cmath>
#include <vector>

namespace aether {

namespace {

bool approxEqual(double a, double b) noexcept
{
    return std::abs(a - b) <= 1e-9 * std::max({1.0, std::abs(a), std::abs(b)});
}

double smoothstep(double edge0, double edge1, double x) noexcept
{
    if (std::abs(edge1 - edge0) <= 1e-9)
        return x >= edge1 ? 1.0 : 0.0;
    const double u = std::clamp((x - edge0) / (edge1 - edge0), 0.0, 1.0);
    return u * u * (3.0 - 2.0 * u);
}

double cubicBezierComponent(double u, double p1, double p2) noexcept
{
    const double inv = 1.0 - u;
    return 3.0 * inv * inv * u * p1 + 3.0 * inv * u * u * p2 + u * u * u;
}

double cubicBezierDerivative(double u, double p1, double p2) noexcept
{
    const double inv = 1.0 - u;
    return 3.0 * inv * inv * p1 + 6.0 * inv * u * (p2 - p1) + 3.0 * u * u * (1.0 - p2);
}

double cubicBezierY(double x, double x1, double y1, double x2, double y2) noexcept
{
    const double clampedX = std::clamp(x, 0.0, 1.0);
    if (clampedX <= 0.0)
        return 0.0;
    if (clampedX >= 1.0)
        return 1.0;

    double lo = 0.0;
    double hi = 1.0;
    double u = clampedX;

    for (int i = 0; i < 6; ++i) {
        const double bx = cubicBezierComponent(u, x1, x2);
        const double err = bx - clampedX;
        if (err < 0.0)
            lo = u;
        else
            hi = u;

        if (std::abs(err) < 1e-6)
            break;

        const double deriv = cubicBezierDerivative(u, x1, x2);
        if (std::abs(deriv) > 1e-6) {
            const double next = u - err / deriv;
            if (next > lo && next < hi)
                u = next;
            else
                u = 0.5 * (lo + hi);
        } else {
            u = 0.5 * (lo + hi);
        }
    }

    return std::clamp(cubicBezierComponent(u, y1, y2), 0.0, 1.0);
}

void drawFlatPill(QPainter* painter, double x0, double x1, double cy, double thickness, const QColor& color, double totalWidth)
{
    const double left = std::max(0.0, x0);
    const double right = std::min(totalWidth, x1);
    const double w = right - left;
    if (w <= 0.25)
        return;

    const double rad = std::min(w, thickness) * 0.5;
    painter->setPen(Qt::NoPen);
    painter->setBrush(color);
    painter->drawRoundedRect(QRectF(left, cy - thickness * 0.5, w, thickness), rad, rad);
}

void drawWavySegment(QPainter* painter,
                     double x0,
                     double x1,
                     double cy,
                     double thickness,
                     double effAmp,
                     double wavelength,
                     double phaseCycles,
                     const QColor& color,
                     double sheenPos,
                     double totalWidth)
{
    const double left = std::max(0.0, x0);
    const double right = std::min(totalWidth, x1);
    const double w = right - left;
    if (w <= 0.25)
        return;

    const double segAmp = effAmp * smoothstep(thickness * 1.15, thickness * 3.0, w);
    if (segAmp <= 0.08) {
        drawFlatPill(painter, left, right, cy, thickness, color, totalWidth);
        if (sheenPos >= -0.25 && sheenPos <= 1.25 && w > thickness) {
            QPainterPath clipPath;
            const double rad = std::min(w, thickness) * 0.5;
            clipPath.addRoundedRect(QRectF(left, cy - thickness * 0.5, w, thickness), rad, rad);

            const double sheenW = std::max(44.0, w * 0.26);
            const double sheenCenter = left + sheenPos * w;
            QLinearGradient grad(sheenCenter - sheenW * 0.5, cy, sheenCenter + sheenW * 0.5, cy);
            grad.setColorAt(0.0, QColor(255, 255, 255, 0));
            grad.setColorAt(0.5, QColor(255, 255, 255, 92));
            grad.setColorAt(1.0, QColor(255, 255, 255, 0));

            painter->save();
            painter->setClipPath(clipPath);
            painter->setPen(Qt::NoPen);
            painter->setBrush(grad);
            painter->drawRect(QRectF(left, cy - thickness * 0.5, w, thickness));
            painter->restore();
        }
        return;
    }

    const double c0 = left + thickness * 0.5;
    const double c1 = right - thickness * 0.5;
    const double span = c1 - c0;
    if (span <= 0.5) {
        drawFlatPill(painter, left, right, cy, thickness, color, totalWidth);
        return;
    }

    const int steps = std::max(12, static_cast<int>(std::ceil(span / 1.5)));
    constexpr double twoPi = 2.0 * 3.14159265358979323846;

    QPainterPath path;
    for (int i = 0; i <= steps; ++i) {
        const double x = c0 + (span * i) / steps;
        const double y = cy + segAmp * std::sin(twoPi * (x / wavelength - phaseCycles));
        if (i == 0)
            path.moveTo(x, y);
        else
            path.lineTo(x, y);
    }

    const QPen pen(color, thickness, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin);
    painter->setBrush(Qt::NoBrush);
    painter->setPen(pen);
    painter->drawPath(path);

    if (sheenPos >= -0.25 && sheenPos <= 1.25) {
        const double sheenCenter = left + sheenPos * w;
        const double halfWidth = std::max(28.0, w * 0.14);
        QLinearGradient grad(sheenCenter - halfWidth, cy, sheenCenter + halfWidth, cy);
        grad.setColorAt(0.0, QColor(255, 255, 255, 0));
        grad.setColorAt(0.5, QColor(255, 255, 255, 92));
        grad.setColorAt(1.0, QColor(255, 255, 255, 0));

        const QPen sheenPen(QBrush(grad), thickness, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin);
        painter->setBrush(Qt::NoBrush);
        painter->setPen(sheenPen);
        painter->drawPath(path);
    }
}

struct ActiveSegment {
    double a = 0.0;
    double b = 0.0;
};

} // namespace

LinearProgressPainter::LinearProgressPainter(QQuickItem* parent)
    : QQuickPaintedItem(parent)
{
    setAntialiasing(true);
    setOpaquePainting(false);
    setRenderTarget(QQuickPaintedItem::Image);
}

void LinearProgressPainter::setProgress(double value)
{
    if (approxEqual(m_progress, value))
        return;
    m_progress = value;
    Q_EMIT progressChanged();
    update();
}

void LinearProgressPainter::setIndeterminate(bool value)
{
    if (m_indeterminate == value)
        return;
    m_indeterminate = value;
    Q_EMIT indeterminateChanged();
    update();
}

void LinearProgressPainter::setIndeterminatePhase(double value)
{
    if (approxEqual(m_indeterminatePhase, value))
        return;
    m_indeterminatePhase = value;
    Q_EMIT indeterminatePhaseChanged();
    update();
}

void LinearProgressPainter::setWavy(bool value)
{
    if (m_wavy == value)
        return;
    m_wavy = value;
    Q_EMIT wavyChanged();
    update();
}

void LinearProgressPainter::setWaveAmplitude(double value)
{
    if (approxEqual(m_waveAmplitude, value))
        return;
    m_waveAmplitude = value;
    Q_EMIT waveAmplitudeChanged();
    update();
}

void LinearProgressPainter::setWaveAmplitudeFactor(double value)
{
    if (approxEqual(m_waveAmplitudeFactor, value))
        return;
    m_waveAmplitudeFactor = value;
    Q_EMIT waveAmplitudeFactorChanged();
    update();
}

void LinearProgressPainter::setWaveLength(double value)
{
    if (approxEqual(m_waveLength, value))
        return;
    m_waveLength = value;
    Q_EMIT waveLengthChanged();
    update();
}

void LinearProgressPainter::setWavePhase(double value)
{
    if (approxEqual(m_wavePhase, value))
        return;
    m_wavePhase = value;
    Q_EMIT wavePhaseChanged();
    update();
}

void LinearProgressPainter::setTrackHeight(double value)
{
    if (approxEqual(m_trackHeight, value))
        return;
    m_trackHeight = value;
    Q_EMIT trackHeightChanged();
    update();
}

void LinearProgressPainter::setTrackGap(double value)
{
    if (approxEqual(m_trackGap, value))
        return;
    m_trackGap = value;
    Q_EMIT trackGapChanged();
    update();
}

void LinearProgressPainter::setShowStopIndicator(bool value)
{
    if (m_showStopIndicator == value)
        return;
    m_showStopIndicator = value;
    Q_EMIT showStopIndicatorChanged();
    update();
}

void LinearProgressPainter::setActiveColor(const QColor& value)
{
    if (m_activeColor == value)
        return;
    m_activeColor = value;
    Q_EMIT activeColorChanged();
    update();
}

void LinearProgressPainter::setTrackColor(const QColor& value)
{
    if (m_trackColor == value)
        return;
    m_trackColor = value;
    Q_EMIT trackColorChanged();
    update();
}

void LinearProgressPainter::setCompletionSheen(double value)
{
    if (approxEqual(m_completionSheen, value))
        return;
    m_completionSheen = value;
    Q_EMIT completionSheenChanged();
    update();
}

void LinearProgressPainter::paint(QPainter* painter)
{
    const double W = width();
    const double H = height();
    if (!painter || W <= 0.5 || H <= 0.5)
        return;

    painter->setRenderHint(QPainter::Antialiasing, true);

    const double cy = H * 0.5;
    const double t = std::max(4.0, m_trackHeight);
    const double r = t * 0.5;
    const double gap = std::max(0.0, m_trackGap);
    const double maxAllowedAmp = std::max(0.0, (H - t) * 0.5 - 0.75);
    const double baseAmp = std::min(std::max(0.0, m_waveAmplitude), maxAllowedAmp)
                           * std::clamp(m_waveAmplitudeFactor, 0.0, 1.0);
    const double wavelength = std::max(12.0, m_waveLength);

    if (!m_indeterminate) {
        const double pos = std::clamp(m_progress, 0.0, 1.0);
        const double activeEnd = pos * W;
        const double dotD = std::min(4.0, t);
        const double dotCx = W - r;

        if (activeEnd <= 0.25) {
            drawFlatPill(painter, 0.0, W, cy, t, m_trackColor, W);
            if (m_showStopIndicator) {
                painter->setPen(Qt::NoPen);
                painter->setBrush(m_activeColor);
                painter->drawEllipse(QPointF(dotCx, cy), dotD * 0.5, dotD * 0.5);
            }
            return;
        }

        const double gapScale = std::clamp(activeEnd / t, 0.0, 1.0);
        const double effGap = gap * gapScale;
        const double trackStart = activeEnd + effGap;

        if (W - trackStart > 0.5)
            drawFlatPill(painter, trackStart, W, cy, t, m_trackColor, W);

        if (m_showStopIndicator) {
            const double clearance = (dotCx - dotD * 0.5) - activeEnd;
            const double stopFactor = std::clamp(clearance / std::max(1.0, gap + dotD), 0.0, 1.0);
            if (stopFactor > 0.01) {
                QColor dotColor = m_activeColor;
                dotColor.setAlphaF(dotColor.alphaF() * stopFactor);
                const double dotRad = (dotD * 0.5) * (0.4 + 0.6 * stopFactor);
                painter->setPen(Qt::NoPen);
                painter->setBrush(dotColor);
                painter->drawEllipse(QPointF(dotCx, cy), dotRad, dotRad);
            }
        }

        const double edgeEnv = smoothstep(0.0, 0.05, pos) * smoothstep(1.0, 0.95, pos);
        const double effAmp = baseAmp * edgeEnv;
        drawWavySegment(painter, 0.0, activeEnd, cy, t, effAmp, wavelength, m_wavePhase, m_activeColor, m_completionSheen, W);
        return;
    }

    const double phase = m_indeterminatePhase - std::floor(m_indeterminatePhase);

    constexpr double bar1HeadEnd = 750.0 / 1800.0;
    constexpr double bar1TailStart = 333.0 / 1800.0;
    constexpr double bar1TailDur = 850.0 / 1800.0;
    constexpr double bar1TailEnd = 1183.0 / 1800.0;

    constexpr double bar2HeadStart = 1000.0 / 1800.0;
    constexpr double bar2HeadDur = 567.0 / 1800.0;
    constexpr double bar2HeadEnd = 1567.0 / 1800.0;
    constexpr double bar2TailStart = 1267.0 / 1800.0;
    constexpr double bar2TailDur = 533.0 / 1800.0;

    const double h1 = (phase <= 0.0) ? 0.0
        : (phase >= bar1HeadEnd ? 1.0 : cubicBezierY(phase / bar1HeadEnd, 0.2, 0.0, 0.4, 1.0));
    const double t1 = (phase <= bar1TailStart) ? 0.0
        : (phase >= bar1TailEnd ? 1.0 : cubicBezierY((phase - bar1TailStart) / bar1TailDur, 0.4, 0.0, 0.2, 1.0));

    const double h2 = (phase <= bar2HeadStart) ? 0.0
        : (phase >= bar2HeadEnd ? 1.0 : cubicBezierY((phase - bar2HeadStart) / bar2HeadDur, 0.1, 0.0, 0.3, 1.0));
    const double t2 = (phase <= bar2TailStart) ? 0.0
        : (phase >= 1.0 ? 1.0 : cubicBezierY((phase - bar2TailStart) / bar2TailDur, 0.4, 0.0, 0.2, 1.0));

    std::vector<ActiveSegment> segments;
    segments.reserve(2);
    if (h1 * W - t1 * W > 0.5)
        segments.push_back({t1 * W, h1 * W});
    if (h2 * W - t2 * W > 0.5)
        segments.push_back({t2 * W, h2 * W});

    std::sort(segments.begin(), segments.end(), [](const ActiveSegment& lhs, const ActiveSegment& rhs) {
        return lhs.a < rhs.a;
    });

    double cursor = 0.0;
    for (const auto& seg : segments) {
        const double segLen = seg.b - seg.a;
        const double ramp = std::clamp(segLen / t, 0.0, 1.0);
        const double leftGap = (seg.a > 0.5) ? gap * ramp : 0.0;
        const double rightGap = (seg.b < W - 0.5) ? gap * ramp : 0.0;

        const double pieceEnd = seg.a - leftGap;
        if (pieceEnd - cursor > 0.5)
            drawFlatPill(painter, cursor, pieceEnd, cy, t, m_trackColor, W);

        cursor = std::max(cursor, seg.b + rightGap);
    }

    if (W - cursor > 0.5)
        drawFlatPill(painter, cursor, W, cy, t, m_trackColor, W);

    for (const auto& seg : segments)
        drawWavySegment(painter, seg.a, seg.b, cy, t, baseAmp, wavelength, m_wavePhase, m_activeColor, -1.0, W);
}

} // namespace aether
