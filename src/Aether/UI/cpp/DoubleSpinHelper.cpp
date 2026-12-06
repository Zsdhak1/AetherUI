#include "DoubleSpinHelper.h"

#include <QtCore/QLocale>

#include <algorithm>
#include <cmath>

namespace aether {

namespace {

double roundToDecimals(double value, int decimals) noexcept
{
    if (!std::isfinite(value)) {
        return 0.0;
    }
    const int prec = std::clamp(decimals, 0, 12);
    const double scale = std::pow(10.0, static_cast<double>(prec));
    const double scaled = value * scale;
    double rounded = 0.0;
    if (std::abs(scaled) < 4.5e15) {
        rounded = static_cast<double>(qRound64(scaled)) / scale;
    } else {
        rounded = std::round(scaled) / scale;
    }
    return (rounded == 0.0) ? 0.0 : rounded;
}

class ExprParser
{
public:
    explicit ExprParser(const QString& input, QChar decimalPoint)
        : m_input(input)
        , m_decimalPoint(decimalPoint)
    {
    }

    bool parse(double& out)
    {
        skipWhitespace();
        if (m_pos >= m_input.size()) {
            return false;
        }
        if (!parseExpression(out, 0)) {
            return false;
        }
        skipWhitespace();
        return (m_pos == m_input.size()) && std::isfinite(out);
    }

private:
    static constexpr int kMaxDepth = 64;

    void skipWhitespace() noexcept
    {
        while (m_pos < m_input.size() && m_input.at(m_pos).isSpace()) {
            ++m_pos;
        }
    }

    bool parseExpression(double& out, int depth)
    {
        if (depth > kMaxDepth || !parseTerm(out, depth + 1)) {
            return false;
        }
        while (true) {
            skipWhitespace();
            if (m_pos >= m_input.size()) {
                break;
            }
            const QChar ch = m_input.at(m_pos);
            if (ch != QLatin1Char('+') && ch != QLatin1Char('-')) {
                break;
            }
            ++m_pos;
            double rhs = 0.0;
            if (!parseTerm(rhs, depth + 1)) {
                return false;
            }
            out = (ch == QLatin1Char('+')) ? (out + rhs) : (out - rhs);
            if (!std::isfinite(out)) {
                return false;
            }
        }
        return true;
    }

    bool parseTerm(double& out, int depth)
    {
        if (depth > kMaxDepth || !parseFactor(out, depth + 1)) {
            return false;
        }
        while (true) {
            skipWhitespace();
            if (m_pos >= m_input.size()) {
                break;
            }
            const QChar ch = m_input.at(m_pos);
            if (ch != QLatin1Char('*') && ch != QLatin1Char('/')) {
                break;
            }
            ++m_pos;
            double rhs = 0.0;
            if (!parseFactor(rhs, depth + 1)) {
                return false;
            }
            if (ch == QLatin1Char('*')) {
                out *= rhs;
            } else {
                if (rhs == 0.0) {
                    return false;
                }
                out /= rhs;
            }
            if (!std::isfinite(out)) {
                return false;
            }
        }
        return true;
    }

    bool parseFactor(double& out, int depth)
    {
        if (depth > kMaxDepth) {
            return false;
        }
        skipWhitespace();
        if (m_pos >= m_input.size()) {
            return false;
        }
        const QChar ch = m_input.at(m_pos);
        if (ch == QLatin1Char('+')) {
            ++m_pos;
            return parseFactor(out, depth + 1);
        }
        if (ch == QLatin1Char('-')) {
            ++m_pos;
            if (!parseFactor(out, depth + 1)) {
                return false;
            }
            out = -out;
            return true;
        }
        if (ch == QLatin1Char('(')) {
            ++m_pos;
            if (!parseExpression(out, depth + 1)) {
                return false;
            }
            skipWhitespace();
            if (m_pos >= m_input.size() || m_input.at(m_pos) != QLatin1Char(')')) {
                return false;
            }
            ++m_pos;
            return true;
        }
        return parseNumber(out);
    }

    bool parseNumber(double& out)
    {
        skipWhitespace();
        const qsizetype start = m_pos;
        bool hasDigits = false;
        bool hasDecimal = false;
        bool hasExponent = false;

        while (m_pos < m_input.size()) {
            const QChar ch = m_input.at(m_pos);
            if (ch.isDigit()) {
                hasDigits = true;
                ++m_pos;
            } else if ((ch == QLatin1Char('.') || ch == m_decimalPoint) && !hasDecimal && !hasExponent) {
                hasDecimal = true;
                ++m_pos;
            } else if ((ch == QLatin1Char('e') || ch == QLatin1Char('E')) && hasDigits && !hasExponent) {
                hasExponent = true;
                ++m_pos;
                if (m_pos < m_input.size()
                    && (m_input.at(m_pos) == QLatin1Char('+') || m_input.at(m_pos) == QLatin1Char('-'))) {
                    ++m_pos;
                }
                if (m_pos >= m_input.size() || !m_input.at(m_pos).isDigit()) {
                    return false;
                }
            } else {
                break;
            }
        }

        if (!hasDigits) {
            return false;
        }

        QString token = m_input.mid(start, m_pos - start);
        if (m_decimalPoint != QLatin1Char('.')) {
            token.replace(m_decimalPoint, QLatin1Char('.'));
        }
        bool ok = false;
        out = QLocale::c().toDouble(token, &ok);
        return ok && std::isfinite(out);
    }

    const QString& m_input;
    QChar m_decimalPoint;
    qsizetype m_pos = 0;
};

} // namespace

DoubleSpinHelper::DoubleSpinHelper(QObject* parent)
    : QObject(parent)
{
}

QString DoubleSpinHelper::formatValue(double value, int decimals, bool groupSeparator) const
{
    const int prec = std::clamp(decimals, 0, 12);
    const double cleanValue = roundToDecimals(value, prec);

    QLocale locale;
    if (groupSeparator) {
        locale.setNumberOptions(locale.numberOptions() & ~QLocale::OmitGroupSeparator);
    } else {
        locale.setNumberOptions(locale.numberOptions() | QLocale::OmitGroupSeparator);
    }
    return locale.toString(cleanValue, 'f', prec);
}

QVariantMap DoubleSpinHelper::parseInput(const QString& text, bool allowExpressions) const
{
    const QString trimmed = text.trimmed();
    if (trimmed.isEmpty()) {
        return {
            {QStringLiteral("ok"), false},
            {QStringLiteral("value"), 0.0}
        };
    }

    const QLocale locale;
    bool ok = false;
    double value = locale.toDouble(trimmed, &ok);
    if (ok && std::isfinite(value)) {
        return {
            {QStringLiteral("ok"), true},
            {QStringLiteral("value"), (value == 0.0) ? 0.0 : value}
        };
    }

    if (locale.decimalPoint() != QLatin1String(".")) {
        value = QLocale::c().toDouble(trimmed, &ok);
        if (ok && std::isfinite(value)) {
            return {
                {QStringLiteral("ok"), true},
                {QStringLiteral("value"), (value == 0.0) ? 0.0 : value}
            };
        }
    }

    if (allowExpressions) {
        const QString dec = locale.decimalPoint();
        const QChar decChar = dec.isEmpty() ? QLatin1Char('.') : dec.at(0);
        ExprParser parser(trimmed, decChar);
        if (parser.parse(value)) {
            return {
                {QStringLiteral("ok"), true},
                {QStringLiteral("value"), (value == 0.0) ? 0.0 : value}
            };
        }
    }

    return {
        {QStringLiteral("ok"), false},
        {QStringLiteral("value"), 0.0}
    };
}

double DoubleSpinHelper::stepValue(double current,
                                   double step,
                                   double factor,
                                   int decimals,
                                   double from,
                                   double to,
                                   bool wrap) const
{
    const int prec = std::clamp(decimals, 0, 12);
    const double lo = std::min(from, to);
    const double hi = std::max(from, to);

    double next = roundToDecimals(current + step * factor, prec);
    constexpr double kEps = 1e-12;

    if (next > hi + kEps) {
        next = wrap ? lo : hi;
    } else if (next < lo - kEps) {
        next = wrap ? hi : lo;
    } else {
        next = std::clamp(next, lo, hi);
    }

    return roundToDecimals(next, prec);
}

} // namespace aether
