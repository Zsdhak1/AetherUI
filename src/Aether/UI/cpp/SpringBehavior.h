#pragma once

#include "AetherUIExport.h"
#include "SpringSolver.h"

#include <QtCore/QPointer>
#include <QtCore/QString>
#include <QtQml/QQmlParserStatus>
#include <QtQml/qqmlregistration.h>

namespace aether {

/**
 * @brief Native C++ physical spring behavior driven by a single process-wide
 * QAbstractAnimation tick driver. Replaces QML QtObject + FrameAnimation + Connections
 * per instance while preserving full `.solver` API compatibility.
 */
class AETHER_UI_EXPORT SpringBehavior : public SpringSolver, public QQmlParserStatus
{
    Q_OBJECT
    Q_INTERFACES(QQmlParserStatus)
    QML_ELEMENT

    Q_PROPERTY(double targetValue READ targetValue WRITE setTargetValue NOTIFY targetValueChanged FINAL)
    Q_PROPERTY(QString preset READ preset WRITE setPreset NOTIFY presetChanged FINAL)
    Q_PROPERTY(aether::SpringSolver* solver READ solver CONSTANT FINAL)

public:
    explicit SpringBehavior(QObject* parent = nullptr);
    ~SpringBehavior() override;

    double targetValue() const noexcept { return m_targetValue; }
    void setTargetValue(double v);

    QString preset() const noexcept { return m_preset; }
    void setPreset(const QString& preset);

    SpringSolver* solver() noexcept { return this; }

    Q_INVOKABLE void applyPreset();

    void classBegin() override;
    void componentComplete() override;

Q_SIGNALS:
    void targetValueChanged();
    void presetChanged();

private:
    void syncRegistration();

    double m_targetValue = 0.0;
    QString m_preset = QStringLiteral("microSnappy");
    bool m_parsing = false;
    bool m_registered = false;

    friend class SpringTickDriver;
};

} // namespace aether
