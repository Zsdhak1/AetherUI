#pragma once

#include "AetherUIExport.h"

#include <QtGui/QColor>
#include <QtQml/qqmlregistration.h>
#include <QtQuick/QQuickPaintedItem>

namespace aether {

class AETHER_UI_EXPORT LinearProgressPainter : public QQuickPaintedItem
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
    Q_PROPERTY(double trackHeight READ trackHeight WRITE setTrackHeight NOTIFY trackHeightChanged FINAL)
    Q_PROPERTY(double trackGap READ trackGap WRITE setTrackGap NOTIFY trackGapChanged FINAL)
    Q_PROPERTY(bool showStopIndicator READ showStopIndicator WRITE setShowStopIndicator NOTIFY showStopIndicatorChanged FINAL)
    Q_PROPERTY(QColor activeColor READ activeColor WRITE setActiveColor NOTIFY activeColorChanged FINAL)
    Q_PROPERTY(QColor trackColor READ trackColor WRITE setTrackColor NOTIFY trackColorChanged FINAL)
    Q_PROPERTY(double completionSheen READ completionSheen WRITE setCompletionSheen NOTIFY completionSheenChanged FINAL)

public:
    explicit LinearProgressPainter(QQuickItem* parent = nullptr);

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

    double trackHeight() const noexcept { return m_trackHeight; }
    void setTrackHeight(double value);

    double trackGap() const noexcept { return m_trackGap; }
    void setTrackGap(double value);

    bool showStopIndicator() const noexcept { return m_showStopIndicator; }
    void setShowStopIndicator(bool value);

    QColor activeColor() const noexcept { return m_activeColor; }
    void setActiveColor(const QColor& value);

    QColor trackColor() const noexcept { return m_trackColor; }
    void setTrackColor(const QColor& value);

    double completionSheen() const noexcept { return m_completionSheen; }
    void setCompletionSheen(double value);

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
    void trackHeightChanged();
    void trackGapChanged();
    void showStopIndicatorChanged();
    void activeColorChanged();
    void trackColorChanged();
    void completionSheenChanged();

private:
    double m_progress = 0.0;
    bool m_indeterminate = false;
    double m_indeterminatePhase = 0.0;
    bool m_wavy = false;
    double m_waveAmplitude = 3.0;
    double m_waveAmplitudeFactor = 0.0;
    double m_waveLength = 32.0;
    double m_wavePhase = 0.0;
    double m_trackHeight = 4.0;
    double m_trackGap = 4.0;
    bool m_showStopIndicator = true;
    QColor m_activeColor{QStringLiteral("#2563EB")};
    QColor m_trackColor{QStringLiteral("#334155")};
    double m_completionSheen = -1.0;
};

} // namespace aether
