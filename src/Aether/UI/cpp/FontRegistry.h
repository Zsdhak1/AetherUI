#pragma once

#include "AetherUIExport.h"

#include <QtCore/QString>

namespace aether {

class AETHER_UI_EXPORT FontRegistry
{
public:
    FontRegistry();

    void ensureInitialized();
    bool isInitialized() const noexcept { return m_initialized; }

    QString uiFontFamily() const;
    QString monoFontFamily() const;
    QString iconOutlineFamily() const;
    QString iconFilledFamily() const;

private:
    static QString defaultUiFallback();
    static QString defaultMonoFallback();

    bool m_initialized = false;
    QString m_uiFontFamily;
    QString m_monoFontFamily;
    QString m_iconOutlineFamily;
    QString m_iconFilledFamily;
};

} // namespace aether
