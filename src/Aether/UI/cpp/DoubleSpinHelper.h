#pragma once

#include "AetherUIExport.h"

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtCore/QVariantMap>
#include <QtQml/qqmlregistration.h>

namespace aether {

class AETHER_UI_EXPORT DoubleSpinHelper : public QObject
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit DoubleSpinHelper(QObject* parent = nullptr);

    Q_INVOKABLE QString formatValue(double value, int decimals, bool groupSeparator = false) const;
    Q_INVOKABLE QVariantMap parseInput(const QString& text, bool allowExpressions = false) const;
    Q_INVOKABLE double stepValue(double current,
                                 double step,
                                 double factor,
                                 int decimals,
                                 double from,
                                 double to,
                                 bool wrap) const;
};

} // namespace aether
