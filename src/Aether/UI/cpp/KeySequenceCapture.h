#pragma once

#include "AetherUIExport.h"

#include <QtCore/QKeyCombination>
#include <QtCore/QString>
#include <QtGui/QKeySequence>
#include <QtQml/qqmlregistration.h>
#include <QtQuick/QQuickItem>

#include <vector>

namespace aether {

class AETHER_UI_EXPORT KeySequenceCapture : public QQuickItem
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QString sequence READ sequence WRITE setSequence NOTIFY sequenceChanged FINAL)
    Q_PROPERTY(QString nativeText READ nativeText NOTIFY sequenceChanged FINAL)
    Q_PROPERTY(QString previewText READ previewText NOTIFY previewTextChanged FINAL)
    Q_PROPERTY(bool recording READ recording WRITE setRecording NOTIFY recordingChanged FINAL)
    Q_PROPERTY(int maxChordLength READ maxChordLength WRITE setMaxChordLength NOTIFY maxChordLengthChanged FINAL)

public:
    explicit KeySequenceCapture(QQuickItem* parent = nullptr);

    QString sequence() const noexcept { return m_sequence; }
    void setSequence(const QString& sequence);

    QString nativeText() const;
    QString previewText() const noexcept { return m_previewText; }

    bool recording() const noexcept { return m_recording; }
    void setRecording(bool recording);

    int maxChordLength() const noexcept { return m_maxChordLength; }
    void setMaxChordLength(int length);

    Q_INVOKABLE void startRecording();
    Q_INVOKABLE void stopRecording();
    Q_INVOKABLE void clear();

Q_SIGNALS:
    void sequenceChanged();
    void previewTextChanged();
    void recordingChanged();
    void maxChordLengthChanged();
    void sequenceEdited(const QString& sequence);
    void conflictCheckRequested(const QString& sequence);
    void recordingCancelled();

protected:
    bool event(QEvent* ev) override;
    void mousePressEvent(QMouseEvent* event) override;
    void focusOutEvent(QFocusEvent* event) override;
    void keyPressEvent(QKeyEvent* event) override;
    void keyReleaseEvent(QKeyEvent* event) override;

private:
    void setPreviewText(const QString& preview);
    void updatePreviewFromModifiers(Qt::KeyboardModifiers mods);
    QKeySequence buildPendingKeySequence() const;

    QString m_sequence;
    QString m_previewText;
    bool m_recording = false;
    int m_maxChordLength = 1;
    std::vector<QKeyCombination> m_pendingKeys;
};

} // namespace aether
