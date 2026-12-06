#pragma once

#include "AetherUIExport.h"

#include <QtGui/QColor>
#include <QtQml/qqmlregistration.h>
#include <QtQuick/QQuickPaintedItem>

namespace aether {

class AETHER_UI_EXPORT CircularProgressPainter : public QQuickPaintedItem
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(double progress READ progress WRITE setProgress NOTIFY progressChanged FINAL)
    Q_PROPERTY(bool indeterminate READ indeterminate WRITE setIndeterminate NOTIFY indeterminateChanged FINAL)
    Q_PROPERTY(double indeterminatePhase READ indeterminatePhase WRITE setIndeterminatePhase NOTIFY indeterminatePhaseChanged FINAL)
    Q_PROPERTY(bool wavy READ wavy WRITE setWavy NOTIFY wavyChanged FINAL)
    Q_PROPERTY(double waveAmplitude READ waveAmplitude WRITE setWaveAmplitude NOTIFY waveAmplitudeChanged FINAL)
    Q_PROPERTY(double waveAmplitudeFactor READ waveAmplitudeFactor WRITE setWaveAmplitudeFactor NOTIFY waveAmplitudeFactorChanged FINAL)
    Q_PROPERTY(double waveLength READ waveLength WRITE setWaveLength NOTIFY waveLengthChanged FINAL)
    Q_PROPERTY(double wavePhase READ wavePhase WRITE setWavePhase NOTIFY wavePhaseChanged FINAL)
    Q_PROPERTY(bool morphing READ morphing WRITE setMorphing NOTIFY morphingChanged FINAL)
    Q_PROPERTY(bool contained READ contained WRITE setContained NOTIFY containedChanged FINAL)
    Q_PROPERTY(double morphPhase READ morphPhase WRITE setMorphPhase NOTIFY morphPhaseChanged FINAL)
    Q_PROPERTY(double strokeWidth READ strokeWidth WRITE setStrokeWidth NOTIFY strokeWidthChanged FINAL)
    Q_PROPERTY(double trackGap READ trackGap WRITE setTrackGap NOTIFY trackGapChanged FINAL)
    Q_PROPERTY(bool showTrack READ showTrack WRITE setShowTrack NOTIFY showTrackChanged FINAL)
    Q_PROPERTY(QColor activeColor READ activeColor WRITE setActiveColor NOTIFY activeColorChanged FINAL)
    Q_PROPERTY(QColor trackColor READ trackColor WRITE setTrackColor NOTIFY trackColorChanged FINAL)
    Q_PROPERTY(double completionPulse READ completionPulse WRITE setCompletionPulse NOTIFY completionPulseChanged FINAL)

public:
    explicit CircularProgressPainter(QQuickItem* parent = nullptr);

    double progress() const noexcept { return m_progress; }
    void setProgress(double value);

    bool indeterminate() const noexcept { return m_indeterminate; }
    void setIndeterminate(bool value);

    double indeterminatePhase() const noexcept { return m_indeterminatePhase; }
    void setIndeterminatePhase(double value);

    bool wavy() const noexcept { return m_wavy; }
    void setWavy(bool value);

    double waveAmplitude() const noexcept { return m_waveAmplitude; }
    void setWaveAmplitude(double value);

    double waveAmplitudeFactor() const noexcept { return m_waveAmplitudeFactor; }
    void setWaveAmplitudeFactor(double value);

    double waveLength() const noexcept { return m_waveLength; }
    void setWaveLength(double value);

    double wavePhase() const noexcept { return m_wavePhase; }
    void setWavePhase(double value);

    bool morphing() const noexcept { return m_morphing; }
    void setMorphing(bool value);

    bool contained() const noexcept { return m_contained; }
    void setContained(bool value);

    double morphPhase() const noexcept { return m_morphPhase; }
    void setMorphPhase(double value);

    double strokeWidth() const noexcept { return m_strokeWidth; }
    void setStrokeWidth(double value);

    double trackGap() const noexcept { return m_trackGap; }
    void setTrackGap(double value);

    bool showTrack() const noexcept { return m_showTrack; }
    void setShowTrack(bool value);

    QColor activeColor() const noexcept { return m_activeColor; }
    void setActiveColor(const QColor& value);

    QColor trackColor() const noexcept { return m_trackColor; }
    void setTrackColor(const QColor& value);

    double completionPulse() const noexcept { return m_completionPulse; }
    void setCompletionPulse(double value);

    void paint(QPainter* painter) override;

Q_SIGNALS:
    void progressChanged();
    void indeterminateChanged();
    void indeterminatePhaseChanged();
    void wavyChanged();
    void waveAmplitudeChanged();
    void waveAmplitudeFactorChanged();
    void waveLengthChanged();
    void wavePhaseChanged();
    void morphingChanged();
    void containedChanged();
    void morphPhaseChanged();
    void strokeWidthChanged();
    void trackGapChanged();
    void showTrackChanged();
    void activeColorChanged();
    void trackColorChanged();
    void completionPulseChanged();

private:
    double m_progress = 0.0;
    bool m_indeterminate = true;
    double m_indeterminatePhase = 0.0;
    bool m_wavy = false;
    double m_waveAmplitude = 2.0;
    double m_waveAmplitudeFactor = 0.0;
    double m_waveLength = 16.0;
    double m_wavePhase = 0.0;
    bool m_morphing = false;
    bool m_contained = false;
    double m_morphPhase = 0.0;
    double m_strokeWidth = 3.0;
    double m_trackGap = 4.0;
    bool m_showTrack = false;
    QColor m_activeColor{QStringLiteral("#2563EB")};
    QColor m_trackColor{QStringLiteral("#334155")};
    double m_completionPulse = 0.0;
};

} // namespace aether
