#include "ColorMath.h"

#include "PaletteEngine.h"

#include "cpp/cam/hct.h"
#include "cpp/utils/utils.h"

#include <algorithm>
#include <cmath>

namespace aether {

namespace {

namespace mcu = ::material_color_utilities;

double normalizeHue(double hue) noexcept
{
    if (!std::isfinite(hue)) {
        return 0.0;
    }
    double wrapped = std::fmod(hue, 360.0);
    if (wrapped < 0.0) {
        wrapped += 360.0;
    }
    return wrapped;
}

bool isHexChar(QChar ch) noexcept
{
    const ushort u = ch.unicode();
    return (u >= u'0' && u <= u'9')
        || (u >= u'a' && u <= u'f')
        || (u >= u'A' && u <= u'F');
}

} // namespace

ColorMath::ColorMath(QObject* parent)
    : QObject(parent)
{
}

QVariantMap ColorMath::colorToHsv(const QColor& color) const
{
    if (!color.isValid()) {
        return {
            {QStringLiteral("h"), 0.0},
            {QStringLiteral("s"), 0.0},
            {QStringLiteral("v"), 0.0},
            {QStringLiteral("a"), 1.0}
        };
    }

    const QColor hsv = color.toHsv();
    const double rawHue = hsv.hsvHueF();
    const double h = (rawHue < 0.0) ? 0.0 : normalizeHue(rawHue * 360.0);
    return {
        {QStringLiteral("h"), h},
        {QStringLiteral("s"), static_cast<double>(hsv.hsvSaturationF())},
        {QStringLiteral("v"), static_cast<double>(hsv.valueF())},
        {QStringLiteral("a"), static_cast<double>(hsv.alphaF())}
    };
}

QColor ColorMath::hsvToColor(double h, double s, double v, double a) const
{
    const double normH = normalizeHue(h) / 360.0;
    const double clampedS = std::clamp(s, 0.0, 1.0);
    const double clampedV = std::clamp(v, 0.0, 1.0);
    const double clampedA = std::clamp(a, 0.0, 1.0);
    return QColor::fromHsvF(
        static_cast<float>(normH),
        static_cast<float>(clampedS),
        static_cast<float>(clampedV),
        static_cast<float>(clampedA));
}

QVariantMap ColorMath::colorToHct(const QColor& color) const
{
    if (!color.isValid()) {
        return {
            {QStringLiteral("h"), 0.0},
            {QStringLiteral("c"), 0.0},
            {QStringLiteral("t"), 0.0},
            {QStringLiteral("a"), 1.0}
        };
    }

    const QColor rgb = color.toRgb();
    const mcu::Argb argb = (0xFFu << 24)
        | (static_cast<mcu::Argb>(rgb.red()) << 16)
        | (static_cast<mcu::Argb>(rgb.green()) << 8)
        | static_cast<mcu::Argb>(rgb.blue());
    const mcu::Hct hct(argb);
    return {
        {QStringLiteral("h"), hct.get_hue()},
        {QStringLiteral("c"), hct.get_chroma()},
        {QStringLiteral("t"), hct.get_tone()},
        {QStringLiteral("a"), static_cast<double>(rgb.alphaF())}
    };
}

QColor ColorMath::hctToColor(double h, double c, double t, double a) const
{
    const mcu::Hct hct(
        normalizeHue(h),
        std::max(0.0, c),
        std::clamp(t, 0.0, 100.0));
    QColor out = QColor::fromRgba(static_cast<QRgb>(hct.ToInt()));
    out.setAlphaF(static_cast<float>(std::clamp(a, 0.0, 1.0)));
    return out;
}

QString ColorMath::toHex(const QColor& color, bool includeAlpha) const
{
    if (!color.isValid()) {
        return {};
    }
    return color.name(includeAlpha ? QColor::HexArgb : QColor::HexRgb).toUpper();
}

QVariantMap ColorMath::parseHex(const QString& hex) const
{
    QString digits = hex.trimmed();
    if (digits.startsWith(QLatin1Char('#'))) {
        digits.remove(0, 1);
    }

    const qsizetype len = digits.size();
    const bool validLength = (len == 3 || len == 4 || len == 6 || len == 8);
    if (!validLength) {
        return {
            {QStringLiteral("ok"), false},
            {QStringLiteral("color"), QColor()}
        };
    }

    for (const QChar ch : digits) {
        if (!isHexChar(ch)) {
            return {
                {QStringLiteral("ok"), false},
                {QStringLiteral("color"), QColor()}
            };
        }
    }

    const QColor parsed = QColor::fromString(QLatin1Char('#') + digits);
    return {
        {QStringLiteral("ok"), parsed.isValid()},
        {QStringLiteral("color"), parsed.isValid() ? parsed : QColor()}
    };
}

double ColorMath::contrastRatio(const QColor& fg, const QColor& bg) const
{
    return PaletteEngine::contrastRatio(fg, bg);
}

QString ColorMath::wcagGrade(const QColor& fg, const QColor& bg) const
{
    const double ratio = PaletteEngine::contrastRatio(fg, bg);
    if (ratio >= 7.0) {
        return QStringLiteral("AAA");
    }
    if (ratio >= 4.5) {
        return QStringLiteral("AA");
    }
    if (ratio >= 3.0) {
        return QStringLiteral("AA Large");
    }
    return QStringLiteral("Fail");
}

} // namespace aether
