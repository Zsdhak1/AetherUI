#include "KeySequenceCapture.h"

#include <QtCore/QEvent>
#include <QtCore/QStringList>
#include <QtGui/QFocusEvent>
#include <QtGui/QKeyEvent>
#include <QtGui/QMouseEvent>

#include <algorithm>

namespace aether {

namespace {

bool isPureModifierKey(int key) noexcept
{
    switch (key) {
    case 0:
    case Qt::Key_unknown:
    case Qt::Key_Control:
    case Qt::Key_Shift:
    case Qt::Key_Alt:
    case Qt::Key_AltGr:
    case Qt::Key_Meta:
    case Qt::Key_Super_L:
    case Qt::Key_Super_R:
    case Qt::Key_Hyper_L:
    case Qt::Key_Hyper_R:
        return true;
    default:
        return false;
    }
}

constexpr Qt::KeyboardModifiers kSupportedModifiers =
    Qt::ControlModifier | Qt::ShiftModifier | Qt::AltModifier | Qt::MetaModifier;

Qt::KeyboardModifiers modifierFromKey(int key) noexcept
{
    switch (key) {
    case Qt::Key_Control:
        return Qt::ControlModifier;
    case Qt::Key_Shift:
        return Qt::ShiftModifier;
    case Qt::Key_Alt:
        return Qt::AltModifier;
    case Qt::Key_Meta:
    case Qt::Key_Super_L:
    case Qt::Key_Super_R:
        return Qt::MetaModifier;
    default:
        return Qt::NoModifier;
    }
}

QString formatModifierPreview(Qt::KeyboardModifiers mods)
{
    QStringList parts;
    if (mods.testFlag(Qt::ControlModifier)) {
        parts.append(QStringLiteral("Ctrl"));
    }
    if (mods.testFlag(Qt::AltModifier)) {
        parts.append(QStringLiteral("Alt"));
    }
    if (mods.testFlag(Qt::ShiftModifier)) {
        parts.append(QStringLiteral("Shift"));
    }
    if (mods.testFlag(Qt::MetaModifier)) {
        parts.append(QStringLiteral("Meta"));
    }
    if (parts.isEmpty()) {
        return {};
    }
    return parts.join(QStringLiteral(" + ")) + QStringLiteral(" + ...");
}

} // namespace

KeySequenceCapture::KeySequenceCapture(QQuickItem* parent)
    : QQuickItem(parent)
{
    setFlag(ItemAcceptsInputMethod, false);
    setAcceptedMouseButtons(Qt::LeftButton);
    setActiveFocusOnTab(true);
}

void KeySequenceCapture::setSequence(const QString& sequence)
{
    const QString trimmed = sequence.trimmed();
    QString normalized;
    if (!trimmed.isEmpty()) {
        normalized = QKeySequence::fromString(trimmed, QKeySequence::PortableText)
                         .toString(QKeySequence::PortableText);
    }
    if (m_sequence == normalized) {
        return;
    }
    m_sequence = normalized;
    emit sequenceChanged();
}

QString KeySequenceCapture::nativeText() const
{
    if (m_sequence.isEmpty()) {
        return {};
    }
    return QKeySequence::fromString(m_sequence, QKeySequence::PortableText)
        .toString(QKeySequence::NativeText);
}

void KeySequenceCapture::setRecording(bool recording)
{
    if (m_recording == recording) {
        return;
    }
    m_recording = recording;
    if (!m_recording) {
        m_pendingKeys.clear();
        setPreviewText({});
    }
    emit recordingChanged();
}

void KeySequenceCapture::setMaxChordLength(int length)
{
    const int clamped = std::clamp(length, 1, 4);
    if (m_maxChordLength == clamped) {
        return;
    }
    m_maxChordLength = clamped;
    emit maxChordLengthChanged();
}

void KeySequenceCapture::startRecording()
{
    m_pendingKeys.clear();
    setPreviewText({});
    forceActiveFocus(Qt::MouseFocusReason);
    setRecording(true);
}

void KeySequenceCapture::stopRecording()
{
    setRecording(false);
}

void KeySequenceCapture::clear()
{
    m_pendingKeys.clear();
    setPreviewText({});
    setSequence({});
}

bool KeySequenceCapture::event(QEvent* ev)
{
    if (m_recording && ev->type() == QEvent::ShortcutOverride) {
        ev->accept();
        return true;
    }
    return QQuickItem::event(ev);
}

void KeySequenceCapture::mousePressEvent(QMouseEvent* event)
{
    if (isEnabled() && event->button() == Qt::LeftButton) {
        startRecording();
        event->accept();
        return;
    }
    QQuickItem::mousePressEvent(event);
}

void KeySequenceCapture::focusOutEvent(QFocusEvent* event)
{
    if (m_recording) {
        setRecording(false);
        emit recordingCancelled();
    }
    QQuickItem::focusOutEvent(event);
}

void KeySequenceCapture::keyPressEvent(QKeyEvent* event)
{
    if (!m_recording) {
        QQuickItem::keyPressEvent(event);
        return;
    }

    event->accept();
    if (event->isAutoRepeat()) {
        return;
    }

    const int key = event->key();
    const Qt::KeyboardModifiers mods = event->modifiers() & kSupportedModifiers;

    if (key == Qt::Key_Escape && mods == Qt::NoModifier) {
        setRecording(false);
        emit recordingCancelled();
        return;
    }

    if (key == Qt::Key_Backspace && mods == Qt::NoModifier && m_pendingKeys.empty()) {
        clear();
        setRecording(false);
        emit sequenceEdited(QString());
        return;
    }

    if (isPureModifierKey(key)) {
        updatePreviewFromModifiers(mods | modifierFromKey(key));
        return;
    }

    const QKeyCombination combo(mods, static_cast<Qt::Key>(key));
    m_pendingKeys.push_back(combo);

    if (static_cast<int>(m_pendingKeys.size()) >= m_maxChordLength) {
        const QKeySequence seq = buildPendingKeySequence();
        const QString portable = seq.toString(QKeySequence::PortableText);
        setRecording(false);
        setSequence(portable);
        emit sequenceEdited(m_sequence);
        emit conflictCheckRequested(m_sequence);
        return;
    }

    const QString partial = buildPendingKeySequence().toString(QKeySequence::NativeText);
    setPreviewText(partial + QStringLiteral(", ..."));
}

void KeySequenceCapture::keyReleaseEvent(QKeyEvent* event)
{
    if (!m_recording) {
        QQuickItem::keyReleaseEvent(event);
        return;
    }

    event->accept();
    if (m_pendingKeys.empty()) {
        const Qt::KeyboardModifiers mods = event->modifiers() & kSupportedModifiers;
        updatePreviewFromModifiers(mods & ~modifierFromKey(event->key()));
    }
}

void KeySequenceCapture::setPreviewText(const QString& preview)
{
    if (m_previewText == preview) {
        return;
    }
    m_previewText = preview;
    emit previewTextChanged();
}

void KeySequenceCapture::updatePreviewFromModifiers(Qt::KeyboardModifiers mods)
{
    const QString modPreview = formatModifierPreview(mods);
    if (m_pendingKeys.empty()) {
        setPreviewText(modPreview);
        return;
    }
    const QString partial = buildPendingKeySequence().toString(QKeySequence::NativeText);
    if (modPreview.isEmpty()) {
        setPreviewText(partial + QStringLiteral(", ..."));
    } else {
        setPreviewText(partial + QStringLiteral(", ") + modPreview);
    }
}

QKeySequence KeySequenceCapture::buildPendingKeySequence() const
{
    const QKeyCombination k0 = m_pendingKeys.size() > 0 ? m_pendingKeys[0] : QKeyCombination();
    const QKeyCombination k1 = m_pendingKeys.size() > 1 ? m_pendingKeys[1] : QKeyCombination();
    const QKeyCombination k2 = m_pendingKeys.size() > 2 ? m_pendingKeys[2] : QKeyCombination();
    const QKeyCombination k3 = m_pendingKeys.size() > 3 ? m_pendingKeys[3] : QKeyCombination();

    switch (m_pendingKeys.size()) {
    case 1:
        return QKeySequence(k0);
    case 2:
        return QKeySequence(k0, k1);
    case 3:
        return QKeySequence(k0, k1, k2);
    default:
        return QKeySequence(k0, k1, k2, k3);
    }
}

} // namespace aether
