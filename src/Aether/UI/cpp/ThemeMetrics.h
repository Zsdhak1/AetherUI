#pragma once

#include "AetherUIExport.h"
#include "Enums.h"

#include <QtCore/QObject>
#include <QtQml/qqmlregistration.h>

namespace aether {

class AETHER_UI_EXPORT ThemeMetrics : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("ThemeMetrics is managed by Theme")

    Q_PROPERTY(int controlHeight READ controlHeight NOTIFY changed FINAL)
    Q_PROPERTY(int smallControlHeight READ smallControlHeight NOTIFY changed FINAL)
    Q_PROPERTY(int touchTargetMin READ touchTargetMin NOTIFY changed FINAL)
    Q_PROPERTY(int rowHeight READ rowHeight NOTIFY changed FINAL)
    Q_PROPERTY(int menuItemHeight READ menuItemHeight NOTIFY changed FINAL)
    Q_PROPERTY(int menuPaddingH READ menuPaddingH NOTIFY changed FINAL)
    Q_PROPERTY(int toolbarHeight READ toolbarHeight NOTIFY changed FINAL)
    Q_PROPERTY(int railCollapsedWidth READ railCollapsedWidth NOTIFY changed FINAL)
    Q_PROPERTY(int railExpandedWidth READ railExpandedWidth NOTIFY changed FINAL)
    Q_PROPERTY(int formPaddingH READ formPaddingH NOTIFY changed FINAL)
    Q_PROPERTY(int iconSizeButton READ iconSizeButton NOTIFY changed FINAL)
    Q_PROPERTY(int iconSizeNav READ iconSizeNav NOTIFY changed FINAL)

    Q_PROPERTY(int radiusNone READ radiusNone CONSTANT FINAL)
    Q_PROPERTY(int radiusXs READ radiusXs CONSTANT FINAL)
    Q_PROPERTY(int radiusSm READ radiusSm CONSTANT FINAL)
    Q_PROPERTY(int radiusMd READ radiusMd CONSTANT FINAL)
    Q_PROPERTY(int radiusLg READ radiusLg CONSTANT FINAL)
    Q_PROPERTY(int radiusLgIncreased READ radiusLgIncreased CONSTANT FINAL)
    Q_PROPERTY(int radiusXl READ radiusXl CONSTANT FINAL)
    Q_PROPERTY(int radiusFull READ radiusFull CONSTANT FINAL)

    Q_PROPERTY(int space2 READ space2 CONSTANT FINAL)
    Q_PROPERTY(int space4 READ space4 CONSTANT FINAL)
    Q_PROPERTY(int space6 READ space6 CONSTANT FINAL)
    Q_PROPERTY(int space8 READ space8 CONSTANT FINAL)
    Q_PROPERTY(int space12 READ space12 CONSTANT FINAL)
    Q_PROPERTY(int space16 READ space16 CONSTANT FINAL)
    Q_PROPERTY(int space20 READ space20 CONSTANT FINAL)
    Q_PROPERTY(int space24 READ space24 CONSTANT FINAL)
    Q_PROPERTY(int space32 READ space32 CONSTANT FINAL)

    Q_PROPERTY(int focusRingWidth READ focusRingWidth CONSTANT FINAL)
    Q_PROPERTY(int focusRingGap READ focusRingGap CONSTANT FINAL)

public:
    explicit ThemeMetrics(QObject* parent = nullptr);

    void applyDensity(Density::Level level);
    Density::Level density() const noexcept { return m_density; }

    int controlHeight() const noexcept { return m_controlHeight; }
    int smallControlHeight() const noexcept { return m_smallControlHeight; }
    int touchTargetMin() const noexcept { return m_touchTargetMin; }
    int rowHeight() const noexcept { return m_rowHeight; }
    int menuItemHeight() const noexcept { return m_menuItemHeight; }
    int menuPaddingH() const noexcept { return m_menuPaddingH; }
    int toolbarHeight() const noexcept { return m_toolbarHeight; }
    int railCollapsedWidth() const noexcept { return m_railCollapsedWidth; }
    int railExpandedWidth() const noexcept { return m_railExpandedWidth; }
    int formPaddingH() const noexcept { return m_formPaddingH; }
    int iconSizeButton() const noexcept { return m_iconSizeButton; }
    int iconSizeNav() const noexcept { return m_iconSizeNav; }

    constexpr int radiusNone() const noexcept { return 0; }
    constexpr int radiusXs() const noexcept { return 4; }
    constexpr int radiusSm() const noexcept { return 8; }
    constexpr int radiusMd() const noexcept { return 12; }
    constexpr int radiusLg() const noexcept { return 16; }
    constexpr int radiusLgIncreased() const noexcept { return 20; }
    constexpr int radiusXl() const noexcept { return 28; }
    constexpr int radiusFull() const noexcept { return 9999; }

    constexpr int space2() const noexcept { return 2; }
    constexpr int space4() const noexcept { return 4; }
    constexpr int space6() const noexcept { return 6; }
    constexpr int space8() const noexcept { return 8; }
    constexpr int space12() const noexcept { return 12; }
    constexpr int space16() const noexcept { return 16; }
    constexpr int space20() const noexcept { return 20; }
    constexpr int space24() const noexcept { return 24; }
    constexpr int space32() const noexcept { return 32; }

    constexpr int focusRingWidth() const noexcept { return 2; }
    constexpr int focusRingGap() const noexcept { return 2; }

Q_SIGNALS:
    void changed();

private:
    void loadTableForDensity(Density::Level level) noexcept;

    Density::Level m_density = Density::Standard;
    int m_controlHeight = 34;
    int m_smallControlHeight = 28;
    int m_touchTargetMin = 34;
    int m_rowHeight = 36;
    int m_menuItemHeight = 32;
    int m_menuPaddingH = 12;
    int m_toolbarHeight = 48;
    int m_railCollapsedWidth = 60;
    int m_railExpandedWidth = 240;
    int m_formPaddingH = 12;
    int m_iconSizeButton = 18;
    int m_iconSizeNav = 20;
};

} // namespace aether
