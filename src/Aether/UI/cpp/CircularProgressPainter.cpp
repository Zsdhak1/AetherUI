#include "CircularProgressPainter.h"

#include <QtGui/QPainter>
#include <QtGui/QPainterPath>
#include <QtGui/QPen>

#include <algorithm>
#include <cmath>

namespace aether {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kTwoPi = 2.0 * kPi;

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

double shapeRadiusFactor(int idx, double theta) noexcept
{
    switch (idx) {
    case 0:
        return 0.87 + 0.13 * std::cos(8.0 * theta);
    case 1:
        return 0.78 + 0.22 * std::cos(4.0 * theta);
    case 2:
        return 0.88 + 0.12 * std::cos(5.0 * theta);
    case 3:
        return 0.76 + 0.24 * std::cos(2.0 * theta);
    case 4:
    default:
        return 0.83 + 0.17 * std::cos(6.0 * theta);
    }
}

void drawFlatArc(QPainter* painter,
                 double cx,
                 double cy,
                 double R,
                 double startRad,
                 double sweepRad,
                 double strokeWidth,
                 const QColor& color)
{
    if (sweepRad <= 0.004)
        return;

    const QPen pen(color, strokeWidth, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin);
    painter->setBrush(Qt::NoBrush);
    painter->setPen(pen);

    if (sweepRad >= kTwoPi - 0.004) {
        painter->drawEllipse(QPointF(cx, cy), R, R);
        return;
    }

    const QRectF arcRect(cx - R, cy - R, R * 2.0, R * 2.0);
    const double qtStartDeg = 90.0 - startRad * (180.0 / kPi);
    const double qtSpanDeg = -sweepRad * (180.0 / kPi);

    QPainterPath path;
    path.arcMoveTo(arcRect, qtStartDeg);
    path.arcTo(arcRect, qtStartDeg, qtSpanDeg);
    painter->drawPath(path);
}

} // namespace

CircularProgressPainter::CircularProgressPainter(QQuickItem* parent)
    : QQuickPaintedItem(parent)
{
    setAntialiasing(true);
    setOpaquePainting(false);
    setRenderTarget(QQuickPaintedItem::Image);
}

void CircularProgressPainter::setProgress(double value)
{
    if (approxEqual(m_progress, value))
        return;
    m_progress = value;
    Q_EMIT progressChanged();
    update();
}

void CircularProgressPainter::setIndeterminate(bool value)
{
    if (m_indeterminate == value)
        return;
    m_indeterminate = value;
    Q_EMIT indeterminateChanged();
    update();
}

void CircularProgressPainter::setIndeterminatePhase(double value)
{
    if (approxEqual(m_indeterminatePhase, value))
        return;
    m_indeterminatePhase = value;
    Q_EMIT indeterminatePhaseChanged();
    update();
}

void CircularProgressPainter::setWavy(bool value)
{
    if (m_wavy == value)
        return;
    m_wavy = value;
    Q_EMIT wavyChanged();
    update();
}

void CircularProgressPainter::setWaveAmplitude(double value)
{
    if (approxEqual(m_waveAmplitude, value))
        return;
    m_waveAmplitude = value;
    Q_EMIT waveAmplitudeChanged();
    update();
}

void CircularProgressPainter::setWaveAmplitudeFactor(double value)
{
    if (approxEqual(m_waveAmplitudeFactor, value))
        return;
    m_waveAmplitudeFactor = value;
    Q_EMIT waveAmplitudeFactorChanged();
    update();
}

void CircularProgressPainter::setWaveLength(double value)
{
    if (approxEqual(m_waveLength, value))
        return;
    m_waveLength = value;
    Q_EMIT waveLengthChanged();
    update();
}

void CircularProgressPainter::setWavePhase(double value)
{
    if (approxEqual(m_wavePhase, value))
        return;
    m_wavePhase = value;
    Q_EMIT wavePhaseChanged();
    update();
}

void CircularProgressPainter::setMorphing(bool value)
{
    if (m_morphing == value)
        return;
    m_morphing = value;
    Q_EMIT morphingChanged();
    update();
}

void CircularProgressPainter::setContained(bool value)
{
    if (m_contained == value)
        return;
    m_contained = value;
    Q_EMIT containedChanged();
    update();
}

void CircularProgressPainter::setMorphPhase(double value)
{
    if (approxEqual(m_morphPhase, value))
        return;
    m_morphPhase = value;
    Q_EMIT morphPhaseChanged();
    update();
}

void CircularProgressPainter::setStrokeWidth(double value)
{
    if (approxEqual(m_strokeWidth, value))
        return;
    m_strokeWidth = value;
    Q_EMIT strokeWidthChanged();
    update();
}

void CircularProgressPainter::setTrackGap(double value)
{
    if (approxEqual(m_trackGap, value))
        return;
    m_trackGap = value;
    Q_EMIT trackGapChanged();
    update();
}

void CircularProgressPainter::setShowTrack(bool value)
{
    if (m_showTrack == value)
        return;
    m_showTrack = value;
    Q_EMIT showTrackChanged();
    update();
}

void CircularProgressPainter::setActiveColor(const QColor& value)
{
    if (m_activeColor == value)
        return;
    m_activeColor = value;
    Q_EMIT activeColorChanged();
    update();
}

void CircularProgressPainter::setTrackColor(const QColor& value)
{
    if (m_trackColor == value)
        return;
    m_trackColor = value;
    Q_EMIT trackColorChanged();
    update();
}

void CircularProgressPainter::setCompletionPulse(double value)
{
    if (approxEqual(m_completionPulse, value))
        return;
    m_completionPulse = value;
    Q_EMIT completionPulseChanged();
    update();
}

void CircularProgressPainter::paint(QPainter* painter)
{
    const double W = width();
    const double H = height();
    const double S = std::min(W, H);
    if (!painter || S <= 2.0)
        return;

    painter->setRenderHint(QPainter::Antialiasing, true);

    const double cx = W * 0.5;
    const double cy = H * 0.5;

    if (m_morphing) {
        if (m_contained) {
            const double bgR = std::max(1.0, S * 0.5 - 0.75);
            painter->setPen(Qt::NoPen);
            painter->setBrush(m_trackColor);
            painter->drawEllipse(QPointF(cx, cy), bgR, bgR);
        }

        const double shapeR = m_contained ? (S * 0.34) : (S * 0.45);
        const double p = m_morphPhase - std::floor(m_morphPhase);
        const double scaled = p * 5.0;
        const int idx0 = static_cast<int>(std::floor(scaled)) % 5;
        const int idx1 = (idx0 + 1) % 5;
        const double u = scaled - std::floor(scaled);
        const double v = std::clamp(u / 0.78, 0.0, 1.0);

        const double raw = 1.0 - std::exp(-5.2 * v) * (std::cos(8.2 * v) + (5.2 / 8.2) * std::sin(8.2 * v));
        const double raw1 = 1.0 - std::exp(-5.2) * (std::cos(8.2) + (5.2 / 8.2) * std::sin(8.2));
        const double eased = (v <= 0.0) ? 0.0 : ((v >= 1.0) ? 1.0 : raw / raw1);
        const double rotRad = (idx0 + eased) * (kPi * 0.5) + p * kTwoPi;

        constexpr int kSamples = 96;
        QPainterPath shapePath;
        for (int i = 0; i < kSamples; ++i) {
            const double theta = (kTwoPi * i) / kSamples;
            const double rf0 = shapeRadiusFactor(idx0, theta);
            const double rf1 = shapeRadiusFactor(idx1, theta);
            const double r = shapeR * (rf0 + (rf1 - rf0) * eased);
            const double ang = theta + rotRad;
            const double x = cx + r * std::cos(ang);
            const double y = cy + r * std::sin(ang);
            if (i == 0)
                shapePath.moveTo(x, y);
            else
                shapePath.lineTo(x, y);
        }
        shapePath.closeSubpath();

        painter->setPen(Qt::NoPen);
        painter->setBrush(m_activeColor);
        painter->drawPath(shapePath);
        return;
    }

    const double t = std::clamp(m_strokeWidth, 1.5, S * 0.25);
    const double maxSafeAmp = std::max(0.0, std::min(3.5, S * 0.09));
    const double ampSetting = std::min(std::max(0.0, m_waveAmplitude), maxSafeAmp);
    const double baseAmp = ampSetting * std::clamp(m_waveAmplitudeFactor, 0.0, 1.0);
    const double radiusMargin = t * 0.5 + (m_wavy ? ampSetting : 0.0) + 0.75;
    const double R = std::max(3.0, S * 0.5 - radiusMargin);

    const double gapPx = std::min(std::max(0.0, m_trackGap), R * 0.65);
    const double gapAngleRad = std::min(0.95, (gapPx + t) / R);

    double startRad = 0.0;
    double sweepRad = 0.0;
    double effAmp = 0.0;

    if (m_indeterminate) {
        const double p = m_indeterminatePhase - std::floor(m_indeterminatePhase);
        const double beatF = p * 4.0;
        const int beat = static_cast<int>(std::floor(beatF));
        const double u = beatF - std::floor(beatF);

        const double headAdd = (u < 0.5) ? cubicBezierY(u * 2.0, 0.4, 0.0, 0.2, 1.0) * 270.0 : 270.0;
        const double tailAdd = (u < 0.5) ? 0.0 : cubicBezierY((u - 0.5) * 2.0, 0.4, 0.0, 0.2, 1.0) * 270.0;

        const double baseDeg = p * 720.0 + beat * 270.0;
        const double startDeg = baseDeg + tailAdd;
        const double sweepDeg = 18.0 + (headAdd - tailAdd);

        startRad = startDeg * (kPi / 180.0);
        sweepRad = sweepDeg * (kPi / 180.0);
        effAmp = baseAmp;
    } else {
        const double pos = std::clamp(m_progress, 0.0, 1.0);
        startRad = 0.0;
        sweepRad = pos * kTwoPi;
        const double edgeEnv = smoothstep(0.0, 0.05, pos) * smoothstep(1.0, 0.95, pos);
        effAmp = baseAmp * edgeEnv;
    }

    if (m_showTrack) {
        if (sweepRad <= 0.004) {
            drawFlatArc(painter, cx, cy, R, 0.0, kTwoPi, t, m_trackColor);
        } else if (sweepRad < kTwoPi - 0.004) {
            const double gapRamp = std::clamp(sweepRad / std::max(0.05, t / R), 0.0, 1.0);
            const double effGapRad = gapAngleRad * gapRamp;
            const double trackStart = startRad + sweepRad + effGapRad;
            const double trackSweep = (kTwoPi - sweepRad) - 2.0 * effGapRad;
            if (trackSweep > 0.01)
                drawFlatArc(painter, cx, cy, R, trackStart, trackSweep, t, m_trackColor);
        }
    }

    if (sweepRad > 0.004) {
        const double arcLen = R * sweepRad;
        const double segAmp = effAmp * smoothstep(t * 1.15, t * 2.8, arcLen);
        if (segAmp <= 0.08) {
            drawFlatArc(painter, cx, cy, R, startRad, sweepRad, t, m_activeColor);
        } else {
            const int waveCount = std::max(6, static_cast<int>(std::lround((kTwoPi * R) / std::max(8.0, m_waveLength))));
            const int steps = std::max(24, static_cast<int>(std::ceil(arcLen / 1.2)));

            QPainterPath path;
            for (int i = 0; i <= steps; ++i) {
                const double theta = startRad + (sweepRad * i) / steps;
                const double r = R + segAmp * std::sin(waveCount * theta - kTwoPi * m_wavePhase);
                const double ang = -kPi * 0.5 + theta;
                const double x = cx + r * std::cos(ang);
                const double y = cy + r * std::sin(ang);
                if (i == 0)
                    path.moveTo(x, y);
                else
                    path.lineTo(x, y);
            }

            const QPen pen(m_activeColor, t, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin);
            painter->setBrush(Qt::NoBrush);
            painter->setPen(pen);
            painter->drawPath(path);
        }
    }

    if (!m_indeterminate && m_completionPulse > 0.001 && m_completionPulse < 0.999) {
        const double pulseR = std::min(S * 0.5 - 1.0, R + m_completionPulse * 3.5);
        QColor pulseColor = m_activeColor;
        pulseColor.setAlphaF(pulseColor.alphaF() * 0.35 * (1.0 - m_completionPulse));
        painter->setBrush(Qt::NoBrush);
        painter->setPen(QPen(pulseColor, std::max(1.2, t * 0.45)));
        painter->drawEllipse(QPointF(cx, cy), pulseR, pulseR);
    }
}

} // namespace aether
