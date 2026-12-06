#pragma once

#include "AetherUIExport.h"
#include "Enums.h"

#include <QtGui/QColor>
#include <QtQml/qqmlregistration.h>
#include <QtQuick/QQuickPaintedItem>

namespace aether {

class AETHER_UI_EXPORT ExpressiveShapePainter : public QQuickPaintedItem
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int shape READ shape WRITE setShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(int fromShape READ fromShape WRITE setFromShape NOTIFY fromShapeChanged FINAL)
    Q_PROPERTY(double morphProgress READ morphProgress WRITE setMorphProgress NOTIFY morphProgressChanged FINAL)
    Q_PROPERTY(double shapeRotation READ shapeRotation WRITE setShapeRotation NOTIFY shapeRotationChanged FINAL)
    Q_PROPERTY(double amplitudeScale READ amplitudeScale WRITE setAmplitudeScale NOTIFY amplitudeScaleChanged FINAL)
    Q_PROPERTY(double contentInset READ contentInset WRITE setContentInset NOTIFY contentInsetChanged FINAL)
    Q_PROPERTY(QColor fillColor READ fillColor WRITE setFillColor NOTIFY fillColorChanged FINAL)
    Q_PROPERTY(QColor strokeColor READ strokeColor WRITE setStrokeColor NOTIFY strokeColorChanged FINAL)
    Q_PROPERTY(double strokeWidth READ strokeWidth WRITE setStrokeWidth NOTIFY strokeWidthChanged FINAL)
    Q_PROPERTY(bool glowEnabled READ glowEnabled WRITE setGlowEnabled NOTIFY glowEnabledChanged FINAL)
    Q_PROPERTY(QColor glowColor READ glowColor WRITE setGlowColor NOTIFY glowColorChanged FINAL)
    Q_PROPERTY(double glowRadius READ glowRadius WRITE setGlowRadius NOTIFY glowRadiusChanged FINAL)
    Q_PROPERTY(double glowOpacity READ glowOpacity WRITE setGlowOpacity NOTIFY glowOpacityChanged FINAL)
    Q_PROPERTY(QColor overlayColor READ overlayColor WRITE setOverlayColor NOTIFY overlayColorChanged FINAL)
    Q_PROPERTY(double overlayOpacity READ overlayOpacity WRITE setOverlayOpacity NOTIFY overlayOpacityChanged FINAL)
    Q_PROPERTY(bool topSpecularEnabled READ topSpecularEnabled WRITE setTopSpecularEnabled NOTIFY topSpecularEnabledChanged FINAL)
    Q_PROPERTY(double topSpecularOpacity READ topSpecularOpacity WRITE setTopSpecularOpacity NOTIFY topSpecularOpacityChanged FINAL)

public:
    explicit ExpressiveShapePainter(QQuickItem* parent = nullptr);

    int shape() const noexcept { return m_shape; }
    void setShape(int value);

    int fromShape() const noexcept { return m_fromShape; }
    void setFromShape(int value);

    double morphProgress() const noexcept { return m_morphProgress; }
    void setMorphProgress(double value);

    double shapeRotation() const noexcept { return m_shapeRotation; }
    void setShapeRotation(double value);

    double amplitudeScale() const noexcept { return m_amplitudeScale; }
    void setAmplitudeScale(double value);

    double contentInset() const noexcept { return m_contentInset; }
    void setContentInset(double value);

    QColor fillColor() const noexcept { return m_fillColor; }
    void setFillColor(const QColor& value);

    QColor strokeColor() const noexcept { return m_strokeColor; }
    void setStrokeColor(const QColor& value);

    double strokeWidth() const noexcept { return m_strokeWidth; }
    void setStrokeWidth(double value);

    bool glowEnabled() const noexcept { return m_glowEnabled; }
    void setGlowEnabled(bool value);

    QColor glowColor() const noexcept { return m_glowColor; }
    void setGlowColor(const QColor& value);

    double glowRadius() const noexcept { return m_glowRadius; }
    void setGlowRadius(double value);

    double glowOpacity() const noexcept { return m_glowOpacity; }
    void setGlowOpacity(double value);

    QColor overlayColor() const noexcept { return m_overlayColor; }
    void setOverlayColor(const QColor& value);

    double overlayOpacity() const noexcept { return m_overlayOpacity; }
    void setOverlayOpacity(double value);

    bool topSpecularEnabled() const noexcept { return m_topSpecularEnabled; }
    void setTopSpecularEnabled(bool value);

    double topSpecularOpacity() const noexcept { return m_topSpecularOpacity; }
    void setTopSpecularOpacity(double value);

    Q_INVOKABLE bool containsShapePoint(double x, double y) const;

    void paint(QPainter* painter) override;

Q_SIGNALS:
    void shapeChanged();
    void fromShapeChanged();
    void morphProgressChanged();
    void shapeRotationChanged();
    void amplitudeScaleChanged();
    void contentInsetChanged();
    void fillColorChanged();
    void strokeColorChanged();
    void strokeWidthChanged();
    void glowEnabledChanged();
    void glowColorChanged();
    void glowRadiusChanged();
    void glowOpacityChanged();
    void overlayColorChanged();
    void overlayOpacityChanged();
    void topSpecularEnabledChanged();
    void topSpecularOpacityChanged();

private:
    double effectiveRadiusAt(double theta) const noexcept;

    int m_shape = ExpressiveShapeType::Cookie9;
    int m_fromShape = ExpressiveShapeType::Circle;
    double m_morphProgress = 1.0;
    double m_shapeRotation = 0.0;
    double m_amplitudeScale = 1.0;
    double m_contentInset = 0.0;
    QColor m_fillColor{QStringLiteral("#2563EB")};
    QColor m_strokeColor{Qt::transparent};
    double m_strokeWidth = 0.0;
    bool m_glowEnabled = false;
    QColor m_glowColor{QStringLiteral("#2563EB")};
    double m_glowRadius = 18.0;
    double m_glowOpacity = 0.42;
    QColor m_overlayColor{Qt::transparent};
    double m_overlayOpacity = 0.0;
    bool m_topSpecularEnabled = false;
    double m_topSpecularOpacity = 0.0;
};

} // namespace aether
