#include "SpringSolver.h"

#include <algorithm>
#include <cmath>

namespace aether {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kDampingEpsilon = 1e-6;
constexpr double kMaxStepDt = 0.1;

} // namespace

SpringSolver::SpringSolver(QObject* parent)
    : QObject(parent)
{
}

void SpringSolver::setValue(double v)
{
    if (!std::isfinite(v) || v == m_value) {
        return;
    }
    m_value = v;
    emit valueChanged();
    updateRunningState();
}

void SpringSolver::setTarget(double t)
{
    if (!std::isfinite(t) || t == m_target) {
        return;
    }
    m_target = t;
    emit targetChanged();
    updateRunningState();
}

void SpringSolver::setVelocity(double v)
{
    if (!std::isfinite(v) || v == m_velocity) {
        return;
    }
    m_velocity = v;
    emit velocityChanged();
    updateRunningState();
}

void SpringSolver::setStiffness(double k)
{
    if (!std::isfinite(k)) {
        return;
    }
    const double safeK = std::max(1e-6, k);
    if (safeK == m_stiffness) {
        return;
    }
    m_stiffness = safeK;
    emit stiffnessChanged();
}

void SpringSolver::setDampingRatio(double zeta)
{
    if (!std::isfinite(zeta)) {
        return;
    }
    const double safeZeta = std::max(0.0, zeta);
    if (safeZeta == m_dampingRatio) {
        return;
    }
    m_dampingRatio = safeZeta;
    emit dampingRatioChanged();
}

void SpringSolver::setPrecision(double p)
{
    if (!std::isfinite(p)) {
        return;
    }
    const double safeP = std::max(1e-9, p);
    if (safeP == m_precision) {
        return;
    }
    m_precision = safeP;
    emit precisionChanged();
    updateRunningState();
}

void SpringSolver::setSwiftUISpring(double duration, double bounce)
{
    if (!std::isfinite(duration) || !std::isfinite(bounce)) {
        return;
    }
    const double safeDuration = std::max(0.001, duration);
    const double safeBounce = std::clamp(bounce, -0.95, 1.0);

    const double omega0 = (2.0 * kPi) / safeDuration;
    const double nextStiffness = omega0 * omega0;
    const double nextDamping = (safeBounce >= 0.0)
        ? (1.0 - safeBounce)
        : (1.0 / (1.0 + safeBounce));

    setStiffness(nextStiffness);
    setDampingRatio(nextDamping);
}

void SpringSolver::step(double dtSeconds)
{
    if (!m_running || !std::isfinite(dtSeconds) || dtSeconds <= 0.0) {
        return;
    }

    const double dt = std::clamp(dtSeconds, 0.0, kMaxStepDt);
    const double omega0 = std::sqrt(std::max(m_stiffness, 1e-8));
    const double zeta = std::max(0.0, m_dampingRatio);

    const double y0 = m_value - m_target;
    const double v0 = m_velocity;

    double nextY = 0.0;
    double nextVel = 0.0;

    if (zeta < 1.0 - kDampingEpsilon) {
        // Underdamped
        const double omegaD = omega0 * std::sqrt(1.0 - zeta * zeta);
        const double a = y0;
        const double b = (v0 + zeta * omega0 * y0) / omegaD;
        const double decay = std::exp(-zeta * omega0 * dt);
        const double cosTerm = std::cos(omegaD * dt);
        const double sinTerm = std::sin(omegaD * dt);

        nextY = decay * (a * cosTerm + b * sinTerm);
        nextVel = decay * (v0 * cosTerm - (a * omegaD + zeta * omega0 * b) * sinTerm);
    } else if (zeta <= 1.0 + kDampingEpsilon) {
        // Critically damped
        const double a = y0;
        const double b = v0 + omega0 * y0;
        const double decay = std::exp(-omega0 * dt);

        nextY = decay * (a + b * dt);
        nextVel = decay * (v0 - omega0 * b * dt);
    } else {
        // Overdamped
        const double gamma = omega0 * std::sqrt(zeta * zeta - 1.0);
        const double r1 = -omega0 * zeta + gamma;
        const double r2 = -omega0 * zeta - gamma;
        const double c1 = (v0 - r2 * y0) / (2.0 * gamma);
        const double c2 = y0 - c1;
        const double e1 = std::exp(r1 * dt);
        const double e2 = std::exp(r2 * dt);

        nextY = c1 * e1 + c2 * e2;
        nextVel = c1 * r1 * e1 + c2 * r2 * e2;
    }

    double nextValue = m_target + nextY;
    bool nextRunning = true;

    if (isWithinSettleThreshold(nextValue, nextVel)) {
        nextValue = m_target;
        nextVel = 0.0;
        nextRunning = false;
    }

    const bool valueDidChange = (nextValue != m_value);
    const bool velDidChange = (nextVel != m_velocity);
    const bool runningDidChange = (nextRunning != m_running);

    m_value = nextValue;
    m_velocity = nextVel;
    m_running = nextRunning;

    if (valueDidChange) {
        emit valueChanged();
    }
    if (velDidChange) {
        emit velocityChanged();
    }
    if (runningDidChange) {
        emit runningChanged();
    }
}

void SpringSolver::snapTo(double v)
{
    if (!std::isfinite(v)) {
        return;
    }

    const bool valueDidChange = (v != m_value);
    const bool targetDidChange = (v != m_target);
    const bool velDidChange = (0.0 != m_velocity);
    const bool runningDidChange = m_running;

    m_value = v;
    m_target = v;
    m_velocity = 0.0;
    m_running = false;

    if (valueDidChange) {
        emit valueChanged();
    }
    if (targetDidChange) {
        emit targetChanged();
    }
    if (velDidChange) {
        emit velocityChanged();
    }
    if (runningDidChange) {
        emit runningChanged();
    }
}

bool SpringSolver::isWithinSettleThreshold(double v, double vel) const noexcept
{
    return std::abs(v - m_target) <= m_precision
        && std::abs(vel) <= m_precision * 10.0;
}

void SpringSolver::updateRunningState()
{
    if (isWithinSettleThreshold(m_value, m_velocity)) {
        const bool valueDidChange = (m_value != m_target);
        const bool velDidChange = (m_velocity != 0.0);
        const bool runningDidChange = m_running;

        m_value = m_target;
        m_velocity = 0.0;
        m_running = false;

        if (valueDidChange) {
            emit valueChanged();
        }
        if (velDidChange) {
            emit velocityChanged();
        }
        if (runningDidChange) {
            emit runningChanged();
        }
    } else if (!m_running) {
        m_running = true;
        emit runningChanged();
    }
}

} // namespace aether
