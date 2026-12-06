#pragma once

#include "AetherUIExport.h"
#include "Enums.h"

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtQml/qqmlregistration.h>

class QJSEngine;
class QQmlEngine;

namespace aether {

class AETHER_UI_EXPORT Haptics : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY enabledChanged FINAL)
    Q_PROPERTY(int triggerCount READ triggerCount NOTIFY triggerCountChanged FINAL)
    Q_PROPERTY(aether::HapticStyle::Style lastStyle READ lastStyle NOTIFY lastStyleChanged FINAL)
    Q_PROPERTY(QString lastStyleName READ lastStyleName NOTIFY lastStyleChanged FINAL)

public:
    static Haptics* instance();
    static Haptics* create(QQmlEngine* qmlEngine, QJSEngine* jsEngine);

    bool enabled() const noexcept { return m_enabled; }
    void setEnabled(bool enabled);

    int triggerCount() const noexcept { return m_triggerCount; }
    HapticStyle::Style lastStyle() const noexcept { return m_lastStyle; }
    QString lastStyleName() const;

    Q_INVOKABLE void trigger(int style);
    Q_INVOKABLE void resetCounters();

Q_SIGNALS:
    void enabledChanged();
    void triggerCountChanged();
    void lastStyleChanged();
    void triggered(aether::HapticStyle::Style style);

private:
    explicit Haptics(QObject* parent = nullptr);
    ~Haptics() override = default;

    bool m_enabled = true;
    int m_triggerCount = 0;
    HapticStyle::Style m_lastStyle = HapticStyle::Light;
};

} // namespace aether
