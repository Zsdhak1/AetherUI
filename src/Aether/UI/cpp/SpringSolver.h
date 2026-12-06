#pragma once

#include "AetherUIExport.h"

#include <QtCore/QObject>
#include <QtQml/qqmlregistration.h>

namespace aether {

class AETHER_UI_EXPORT SpringSolver : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(double value READ value WRITE setValue NOTIFY valueChanged FINAL)
    Q_PROPERTY(double target READ target WRITE setTarget NOTIFY targetChanged FINAL)
    Q_PROPERTY(double velocity READ velocity WRITE setVelocity NOTIFY velocityChanged FINAL)
    Q_PROPERTY(double stiffness READ stiffness WRITE setStiffness NOTIFY stiffnessChanged FINAL)
    Q_PROPERTY(double dampingRatio READ dampingRatio WRITE setDampingRatio NOTIFY dampingRatioChanged FINAL)
    Q_PROPERTY(bool running READ running NOTIFY runningChanged FINAL)
    Q_PROPERTY(double precision READ precision WRITE setPrecision NOTIFY precisionChanged FINAL)

public:
    explicit SpringSolver(QObject* parent = nullptr);

    double value() const noexcept { return m_value; }
    void setValue(double v);

    double target() const noexcept { return m_target; }
    void setTarget(double t);

    double velocity() const noexcept { return m_velocity; }
    void setVelocity(double v);

    double stiffness() const noexcept { return m_stiffness; }
    void setStiffness(double k);

    double dampingRatio() const noexcept { return m_dampingRatio; }
    void setDampingRatio(double zeta);

    bool running() const noexcept { return m_running; }

    double precision() const noexcept { return m_precision; }
    void setPrecision(double p);

    Q_INVOKABLE void setSwiftUISpring(double duration, double bounce);
    Q_INVOKABLE void step(double dtSeconds);
    Q_INVOKABLE void snapTo(double v);

Q_SIGNALS:
    void valueChanged();
    void targetChanged();
    void velocityChanged();
    void stiffnessChanged();
    void dampingRatioChanged();
    void runningChanged();
    void precisionChanged();

private:
    bool isWithinSettleThreshold(double v, double vel) const noexcept;
    void updateRunningState();

    double m_value = 0.0;
    double m_target = 0.0;
    double m_velocity = 0.0;
    double m_stiffness = 815.67;
    double m_dampingRatio = 0.88;
    double m_precision = 1e-4;
    bool m_running = false;
};

} // namespace aether
