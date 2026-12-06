#pragma once

#include "AetherUIExport.h"

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtCore/QVariantMap>
#include <QtGui/QColor>
#include <QtQml/qqmlregistration.h>

namespace aether {

class AETHER_UI_EXPORT ColorMath : public QObject
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit ColorMath(QObject* parent = nullptr);

    Q_INVOKABLE QVariantMap colorToHsv(const QColor& color) const;
    Q_INVOKABLE QColor hsvToColor(double h, double s, double v, double a = 1.0) const;

    Q_INVOKABLE QVariantMap colorToHct(const QColor& color) const;
    Q_INVOKABLE QColor hctToColor(double h, double c, double t, double a = 1.0) const;

    Q_INVOKABLE QString toHex(const QColor& color, bool includeAlpha = false) const;
    Q_INVOKABLE QVariantMap parseHex(const QString& hex) const;

    Q_INVOKABLE double contrastRatio(const QColor& fg, const QColor& bg) const;
    Q_INVOKABLE QString wcagGrade(const QColor& fg, const QColor& bg) const;
};

} // namespace aether
