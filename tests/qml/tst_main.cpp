#include <QQmlEngine>
#include <QtQuickTest/quicktest.h>
#include <QtTest/QTest>

class AetherQmlTestSetup : public QObject
{
    Q_OBJECT

public slots:
    void applicationAvailable()
    {
        QTest::failOnWarning();
    }

    void qmlEngineAvailable(QQmlEngine* engine)
    {
        engine->addImportPath(QStringLiteral("qrc:/qt/qml"));
#ifdef AETHER_QML_IMPORT_DIR
        engine->addImportPath(QStringLiteral(AETHER_QML_IMPORT_DIR));
#endif
    }
};

QUICK_TEST_MAIN_WITH_SETUP(AetherQmlL0Test, AetherQmlTestSetup)
#include "tst_main.moc"
