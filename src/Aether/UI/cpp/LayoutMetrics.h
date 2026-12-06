#pragma once

#include "AetherUIExport.h"
#include "Enums.h"

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtQml/qqmlregistration.h>

namespace aether {

class AETHER_UI_EXPORT LayoutMetrics : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(double viewportWidth READ viewportWidth WRITE setViewportWidth NOTIFY viewportWidthChanged FINAL)
    Q_PROPERTY(double viewportHeight READ viewportHeight WRITE setViewportHeight NOTIFY viewportHeightChanged FINAL)
    Q_PROPERTY(aether::WindowSizeClass::SizeClass sizeClass READ sizeClass NOTIFY sizeClassChanged FINAL)
    Q_PROPERTY(bool isCompact READ isCompact NOTIFY sizeClassChanged FINAL)
    Q_PROPERTY(bool isMedium READ isMedium NOTIFY sizeClassChanged FINAL)
    Q_PROPERTY(bool isExpanded READ isExpanded NOTIFY sizeClassChanged FINAL)
    Q_PROPERTY(bool isLarge READ isLarge NOTIFY sizeClassChanged FINAL)
    Q_PROPERTY(bool isExtraLarge READ isExtraLarge NOTIFY sizeClassChanged FINAL)
    Q_PROPERTY(bool isPortrait READ isPortrait NOTIFY orientationChanged FINAL)
    Q_PROPERTY(int gridColumns READ gridColumns NOTIFY sizeClassChanged FINAL)
    Q_PROPERTY(int pageMargin READ pageMargin NOTIFY sizeClassChanged FINAL)
    Q_PROPERTY(int gutter READ gutter NOTIFY sizeClassChanged FINAL)
    Q_PROPERTY(int maxContentWidth READ maxContentWidth NOTIFY sizeClassChanged FINAL)

    Q_PROPERTY(double safeAreaTop READ safeAreaTop WRITE setSafeAreaTop NOTIFY safeAreaChanged FINAL)
    Q_PROPERTY(double safeAreaBottom READ safeAreaBottom WRITE setSafeAreaBottom NOTIFY safeAreaChanged FINAL)
    Q_PROPERTY(double safeAreaLeft READ safeAreaLeft WRITE setSafeAreaLeft NOTIFY safeAreaChanged FINAL)
    Q_PROPERTY(double safeAreaRight READ safeAreaRight WRITE setSafeAreaRight NOTIFY safeAreaChanged FINAL)

    Q_PROPERTY(double keyboardHeight READ keyboardHeight WRITE setKeyboardHeight NOTIFY keyboardChanged FINAL)
    Q_PROPERTY(bool keyboardVisible READ keyboardVisible NOTIFY keyboardChanged FINAL)
    Q_PROPERTY(double effectiveBottomInset READ effectiveBottomInset NOTIFY effectiveBottomInsetChanged FINAL)

public:
    explicit LayoutMetrics(QObject* parent = nullptr);

    static WindowSizeClass::SizeClass classifyWidth(double width) noexcept;
    static int recommendedMaxContentWidth(WindowSizeClass::SizeClass sc) noexcept;

    double viewportWidth() const noexcept { return m_viewportWidth; }
    void setViewportWidth(double width);

    double viewportHeight() const noexcept { return m_viewportHeight; }
    void setViewportHeight(double height);

    WindowSizeClass::SizeClass sizeClass() const noexcept { return classifyWidth(m_viewportWidth); }
    bool isCompact() const noexcept { return sizeClass() == WindowSizeClass::Compact; }
    bool isMedium() const noexcept { return sizeClass() == WindowSizeClass::Medium; }
    bool isExpanded() const noexcept { return sizeClass() == WindowSizeClass::Expanded; }
    bool isLarge() const noexcept { return sizeClass() == WindowSizeClass::Large; }
    bool isExtraLarge() const noexcept { return sizeClass() == WindowSizeClass::ExtraLarge; }
    bool isPortrait() const noexcept { return m_viewportHeight > m_viewportWidth; }

    int gridColumns() const noexcept;
    int pageMargin() const noexcept;
    int gutter() const noexcept;
    int maxContentWidth() const noexcept;

    double safeAreaTop() const noexcept { return m_safeAreaTop; }
    void setSafeAreaTop(double top);

    double safeAreaBottom() const noexcept { return m_safeAreaBottom; }
    void setSafeAreaBottom(double bottom);

    double safeAreaLeft() const noexcept { return m_safeAreaLeft; }
    void setSafeAreaLeft(double left);

    double safeAreaRight() const noexcept { return m_safeAreaRight; }
    void setSafeAreaRight(double right);

    double keyboardHeight() const noexcept { return m_keyboardHeight; }
    void setKeyboardHeight(double height);

    bool keyboardVisible() const noexcept { return m_keyboardHeight > 0.5; }
    double effectiveBottomInset() const noexcept;

    Q_INVOKABLE QString sizeClassName() const;

Q_SIGNALS:
    void viewportWidthChanged();
    void viewportHeightChanged();
    void sizeClassChanged();
    void orientationChanged();
    void safeAreaChanged();
    void keyboardChanged();
    void effectiveBottomInsetChanged();

private:
    double m_viewportWidth = 1280.0;
    double m_viewportHeight = 800.0;
    double m_safeAreaTop = 0.0;
    double m_safeAreaBottom = 0.0;
    double m_safeAreaLeft = 0.0;
    double m_safeAreaRight = 0.0;
    double m_keyboardHeight = 0.0;
};

} // namespace aether
