#include "FontRegistry.h"

#include <QtCore/QSet>
#include <QtCore/QStringList>
#include <QtGui/QFont>
#include <QtGui/QFontDatabase>
#include <QtGui/QGuiApplication>

namespace aether {

namespace {

QStringList platformUiCandidates()
{
#if defined(Q_OS_WIN)
    return {
        QStringLiteral("Segoe UI Variable Text"),
        QStringLiteral("Segoe UI"),
        QStringLiteral("Microsoft YaHei UI"),
        QStringLiteral("SimHei")
    };
#elif defined(Q_OS_MACOS)
    return {
        QStringLiteral(".AppleSystemUIFont"),
        QStringLiteral("SF Pro Text"),
        QStringLiteral("PingFang SC")
    };
#else
    return {
        QStringLiteral("Inter"),
        QStringLiteral("Noto Sans"),
        QStringLiteral("Noto Sans CJK SC"),
        QStringLiteral("WenQuanYi Micro Hei")
    };
#endif
}

QStringList platformMonoCandidates()
{
#if defined(Q_OS_WIN)
    return {
        QStringLiteral("Cascadia Mono"),
        QStringLiteral("Consolas"),
        QStringLiteral("Microsoft YaHei UI")
    };
#elif defined(Q_OS_MACOS)
    return {
        QStringLiteral("SF Mono"),
        QStringLiteral("Menlo"),
        QStringLiteral("PingFang SC")
    };
#else
    return {
        QStringLiteral("JetBrains Mono"),
        QStringLiteral("Noto Sans Mono"),
        QStringLiteral("Noto Sans CJK SC")
    };
#endif
}

QString pickInstalledFamily(const QStringList& candidates,
                            const QString& systemFallback,
                            QStringList& outFallbacks)
{
    QString primary;
    outFallbacks.clear();

    for (const QString& candidate : candidates) {
        if (QFontDatabase::hasFamily(candidate)) {
            if (primary.isEmpty()) {
                primary = candidate;
            } else {
                outFallbacks.append(candidate);
            }
        }
    }

    if (primary.isEmpty()) {
        primary = systemFallback;
        for (const QString& candidate : candidates) {
            if (candidate != primary && QFontDatabase::hasFamily(candidate)) {
                outFallbacks.append(candidate);
            }
        }
    }

    return primary;
}

QString loadBundledFontFamily(const QString& resourcePath, const QString& fallbackName)
{
    const int fontId = QFontDatabase::addApplicationFont(resourcePath);
    if (fontId >= 0) {
        const QStringList families = QFontDatabase::applicationFontFamilies(fontId);
        if (!families.isEmpty()) {
            return families.constFirst();
        }
    }
    return fallbackName;
}

} // namespace

FontRegistry::FontRegistry()
    : m_uiFontFamily(defaultUiFallback())
    , m_monoFontFamily(defaultMonoFallback())
    , m_iconOutlineFamily(QStringLiteral("Material Symbols Rounded"))
    , m_iconFilledFamily(QStringLiteral("Material Symbols Rounded Filled"))
{
}

QString FontRegistry::defaultUiFallback()
{
    const QStringList candidates = platformUiCandidates();
    return candidates.isEmpty() ? QStringLiteral("Sans Serif") : candidates.constFirst();
}

QString FontRegistry::defaultMonoFallback()
{
    const QStringList candidates = platformMonoCandidates();
    return candidates.isEmpty() ? QStringLiteral("Monospace") : candidates.constFirst();
}

void FontRegistry::ensureInitialized()
{
    if (m_initialized || QGuiApplication::instance() == nullptr) {
        return;
    }

    QStringList uiFallbacks;
    const QString generalFallback = QFontDatabase::systemFont(QFontDatabase::GeneralFont).family();
    m_uiFontFamily = pickInstalledFamily(
        platformUiCandidates(),
        generalFallback.isEmpty() ? defaultUiFallback() : generalFallback,
        uiFallbacks);
    if (!m_uiFontFamily.isEmpty() && !uiFallbacks.isEmpty()) {
        QFont::insertSubstitutions(m_uiFontFamily, uiFallbacks);
    }

    QStringList monoFallbacks;
    const QString fixedFallback = QFontDatabase::systemFont(QFontDatabase::FixedFont).family();
    m_monoFontFamily = pickInstalledFamily(
        platformMonoCandidates(),
        fixedFallback.isEmpty() ? defaultMonoFallback() : fixedFallback,
        monoFallbacks);
    if (!m_monoFontFamily.isEmpty() && !monoFallbacks.isEmpty()) {
        QFont::insertSubstitutions(m_monoFontFamily, monoFallbacks);
    }

    m_iconOutlineFamily = loadBundledFontFamily(
        QStringLiteral(":/qt/qml/Aether/UI/assets/MaterialSymbolsRounded-Subset.ttf"),
        QStringLiteral("Material Symbols Rounded"));
    m_iconFilledFamily = loadBundledFontFamily(
        QStringLiteral(":/qt/qml/Aether/UI/assets/MaterialSymbolsRounded-Filled-Subset.ttf"),
        QStringLiteral("Material Symbols Rounded Filled"));

    m_initialized = true;
}

QString FontRegistry::uiFontFamily() const
{
    return m_uiFontFamily;
}

QString FontRegistry::monoFontFamily() const
{
    return m_monoFontFamily;
}

QString FontRegistry::iconOutlineFamily() const
{
    return m_iconOutlineFamily;
}

QString FontRegistry::iconFilledFamily() const
{
    return m_iconFilledFamily;
}

} // namespace aether
