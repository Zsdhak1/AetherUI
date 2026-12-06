#include "Haptics.h"

#include <QtQml/QJSEngine>
#include <QtQml/QQmlEngine>

#include <algorithm>

namespace aether {

Haptics* Haptics::instance()
{
    static Haptics* s_instance = new Haptics(nullptr);
    return s_instance;
}

Haptics* Haptics::create(QQmlEngine* qmlEngine, QJSEngine* jsEngine)
{
    Q_UNUSED(qmlEngine);
    Q_UNUSED(jsEngine);
    Haptics* inst = instance();
    QJSEngine::setObjectOwnership(inst, QQmlEngine::CppOwnership);
    return inst;
}

Haptics::Haptics(QObject* parent)
    : QObject(parent)
{
}

void Haptics::setEnabled(bool enabled)
{
    if (enabled == m_enabled) {
        return;
    }
    m_enabled = enabled;
    emit enabledChanged();
}

QString Haptics::lastStyleName() const
{
    switch (m_lastStyle) {
    case HapticStyle::Light:
        return QStringLiteral("Light");
    case HapticStyle::Selection:
        return QStringLiteral("Selection");
    case HapticStyle::Impact:
        return QStringLiteral("Impact");
    case HapticStyle::Success:
        return QStringLiteral("Success");
    case HapticStyle::Warning:
        return QStringLiteral("Warning");
    case HapticStyle::Error:
        return QStringLiteral("Error");
    }
    return QStringLiteral("Light");
}

void Haptics::trigger(int style)
{
    if (!m_enabled) {
        return;
    }
    const int clamped = std::clamp(style, static_cast<int>(HapticStyle::Light), static_cast<int>(HapticStyle::Error));
    const auto resolved = static_cast<HapticStyle::Style>(clamped);
    const bool styleChanged = (resolved != m_lastStyle);
    m_lastStyle = resolved;
    ++m_triggerCount;

    // Platform haptic hook point (Android VibrationEffect / iOS UIFeedbackGenerator).
    // Windows/Linux desktop remains a silent no-op while preserving instrumentation.

    if (styleChanged) {
        emit lastStyleChanged();
    }
    emit triggerCountChanged();
    emit triggered(m_lastStyle);
}

void Haptics::resetCounters()
{
    if (m_triggerCount == 0 && m_lastStyle == HapticStyle::Light) {
        return;
    }
    const bool countChanged = (m_triggerCount != 0);
    const bool styleChanged = (m_lastStyle != HapticStyle::Light);
    m_triggerCount = 0;
    m_lastStyle = HapticStyle::Light;
    if (styleChanged) {
        emit lastStyleChanged();
    }
    if (countChanged) {
        emit triggerCountChanged();
    }
}

} // namespace aether
