#include "SpringBehavior.h"
#include "Theme.h"

#include <QtCore/QAbstractAnimation>
#include <QtCore/QCoreApplication>
#include <QtCore/QPointer>
#include <QtCore/QVector>

#include <algorithm>
#include <cmath>

namespace aether {

class SpringTickDriver final : public QAbstractAnimation
{
public:
    static SpringTickDriver* instance()
    {
        if (!QCoreApplication::instance()) {
            return nullptr;
        }
        static SpringTickDriver* s_driver = []() {
            auto* drv = new SpringTickDriver(QCoreApplication::instance());
            if (Theme* theme = Theme::instance()) {
                QObject::connect(theme, &Theme::reduceMotionChanged, drv, [drv, theme]() {
                    if (theme->reduceMotion()) {
                        drv->snapAllActive();
                    }
                });
            }
            return drv;
        }();
        return s_driver;
    }

    int duration() const override { return -1; }

    void registerSpring(SpringBehavior* spring)
    {
        if (!spring || spring->m_registered) {
            return;
        }
        spring->m_registered = true;
        m_active.push_back(spring);
        if (state() != QAbstractAnimation::Running) {
            m_hasLastTime = false;
            start();
        }
    }

    void unregisterSpring(SpringBehavior* spring)
    {
        if (!spring || !spring->m_registered) {
            return;
        }
        spring->m_registered = false;
        for (int i = m_active.size() - 1; i >= 0; --i) {
            if (m_active[i].isNull() || m_active[i].data() == spring) {
                m_active.removeAt(i);
            }
        }
        if (m_active.isEmpty() && state() == QAbstractAnimation::Running) {
            m_hasLastTime = false;
            stop();
        }
    }

    void snapAllActive()
    {
        const QVector<QPointer<SpringBehavior>> snapshot = m_active;
        for (const auto& sp : snapshot) {
            if (sp) {
                sp->snapTo(sp->targetValue());
            }
        }
        m_active.clear();
        m_hasLastTime = false;
        if (state() == QAbstractAnimation::Running) {
            stop();
        }
    }

protected:
    void updateCurrentTime(int currentTime) override
    {
        if (m_active.isEmpty()) {
            m_hasLastTime = false;
            stop();
            return;
        }

        if (!m_hasLastTime) {
            m_lastTimeMs = currentTime;
            m_hasLastTime = true;
            if (currentTime <= 0) {
                return;
            }
        }
        const int deltaMs = currentTime - m_lastTimeMs;
        if (deltaMs <= 0) {
            return;
        }
        m_lastTimeMs = currentTime;
        const double dt = std::clamp(static_cast<double>(deltaMs) / 1000.0, 0.001, 0.05);

        if (Theme* theme = Theme::instance(); theme && theme->reduceMotion()) {
            snapAllActive();
            return;
        }

        // Snapshot so step() -> runningChanged() -> unregisterSpring() does not mutate mid-loop.
        const QVector<QPointer<SpringBehavior>> snapshot = m_active;
        for (const auto& sp : snapshot) {
            if (sp && sp->running()) {
                sp->step(dt);
            }
        }

        for (int i = m_active.size() - 1; i >= 0; --i) {
            SpringBehavior* sp = m_active[i].data();
            if (!sp || !sp->running()) {
                if (sp) {
                    sp->m_registered = false;
                }
                m_active.removeAt(i);
            }
        }

        if (m_active.isEmpty()) {
            m_hasLastTime = false;
            stop();
        }
    }

private:
    explicit SpringTickDriver(QObject* parent = nullptr)
        : QAbstractAnimation(parent)
    {
    }

    QVector<QPointer<SpringBehavior>> m_active;
    int m_lastTimeMs = 0;
    bool m_hasLastTime = false;
};

SpringBehavior::SpringBehavior(QObject* parent)
    : SpringSolver(parent)
{
    applyPreset();
    connect(this, &SpringSolver::runningChanged, this, &SpringBehavior::syncRegistration);
}

SpringBehavior::~SpringBehavior()
{
    if (m_registered) {
        if (SpringTickDriver* drv = SpringTickDriver::instance()) {
            drv->unregisterSpring(this);
        } else {
            m_registered = false;
        }
    }
}

void SpringBehavior::setTargetValue(double v)
{
    if (!std::isfinite(v) || v == m_targetValue) {
        return;
    }
    m_targetValue = v;
    emit targetValueChanged();

    if (m_parsing) {
        return;
    }

    if (Theme* theme = Theme::instance(); theme && theme->reduceMotion()) {
        snapTo(m_targetValue);
    } else {
        setTarget(m_targetValue);
    }
}

void SpringBehavior::setPreset(const QString& preset)
{
    if (preset == m_preset) {
        return;
    }
    m_preset = preset;
    emit presetChanged();

    if (!m_parsing) {
        applyPreset();
    }
}

void SpringBehavior::applyPreset()
{
    if (m_preset == QLatin1String("microSnappy")) {
        setSwiftUISpring(0.22, 0.12);
    } else if (m_preset == QLatin1String("popoverSnappy")) {
        setSwiftUISpring(0.26, 0.15);
    } else if (m_preset == QLatin1String("sheetSmooth")) {
        setSwiftUISpring(0.32, 0.0);
    } else if (m_preset == QLatin1String("dialogEnter")) {
        setSwiftUISpring(0.24, 0.10);
    }
}

void SpringBehavior::classBegin()
{
    m_parsing = true;
}

void SpringBehavior::componentComplete()
{
    m_parsing = false;
    applyPreset();
    snapTo(m_targetValue);
    syncRegistration();
}

void SpringBehavior::syncRegistration()
{
    SpringTickDriver* drv = SpringTickDriver::instance();
    if (!drv) {
        return;
    }
    const bool reduce = Theme::instance() && Theme::instance()->reduceMotion();
    if (!m_parsing && running() && !reduce) {
        drv->registerSpring(this);
    } else if (m_registered) {
        drv->unregisterSpring(this);
    }
}

} // namespace aether
