#include <QDir>
#include <QElapsedTimer>
#include <QGuiApplication>
#include <QImage>
#include <QMetaObject>
#include <QQmlApplicationEngine>
#include <QQuickWindow>
#include <QString>
#include <QTimer>
#include <QUrl>
#include <QtQml/QQmlExtensionPlugin>

#include <cstdio>
#include <functional>
#include <vector>

#ifdef Q_OS_WIN
#include <QAbstractNativeEventFilter>
#include <windows.h>

namespace {
// Avoid Qt 6 UIA accessibility dangling-pointer issues on Windows automation queries.
class UiaBlocker final : public QAbstractNativeEventFilter
{
public:
    bool nativeEventFilter(const QByteArray& eventType, void* message, qintptr* result) override
    {
        if (eventType == "windows_generic_MSG") {
            if (static_cast<MSG*>(message)->message == WM_GETOBJECT) {
                *result = 0;
                return true;
            }
        }
        return false;
    }
};
} // namespace
#endif

struct CaptureStep {
    bool dark = true;
    int density = 1; // 0=Compact, 1=Standard, 2=Touch
    double contrastLevel = 0.0;
    const char* seedHex = "#2563EB";
    bool simulateSoftware = false;
    int springIdx = 0;
    int pageIdx = 2;
    int overlayMode = 0; // 0=none, 1=dialog, 2=menu
    const char* filename = nullptr;
};

int main(int argc, char* argv[])
{
    QGuiApplication app(argc, argv);

#ifdef Q_OS_WIN
    static UiaBlocker uiaBlocker;
    app.installNativeEventFilter(&uiaBlocker);
#endif

    QCoreApplication::setApplicationName(QStringLiteral("AetherGallery"));
    QCoreApplication::setApplicationVersion(QStringLiteral("0.1.0"));

    QString captureDir;
    QString captureSuite = QStringLiteral("m3");
    for (int i = 1; i < argc; ++i) {
        const QString arg = QString::fromLocal8Bit(argv[i]);
        if (arg == QLatin1String("--capture") && i + 1 < argc) {
            captureDir = QString::fromLocal8Bit(argv[++i]);
        } else if (arg == QLatin1String("--capture-suite") && i + 1 < argc) {
            captureSuite = QString::fromLocal8Bit(argv[++i]);
        }
    }

    QQmlApplicationEngine engine;
    int warningCount = 0;
    QObject::connect(&engine, &QQmlApplicationEngine::warnings, &app,
                     [&warningCount](const QList<QQmlError>& warnings) {
                         for (const QQmlError& w : warnings) {
                             ++warningCount;
                             std::fprintf(stderr, "QML_WARN: %s\n", qPrintable(w.toString()));
                         }
                         std::fflush(stderr);
                     });

    engine.addImportPath(QStringLiteral("qrc:/qt/qml"));
#ifdef AETHER_QML_IMPORT_DIR
    engine.addImportPath(QStringLiteral(AETHER_QML_IMPORT_DIR));
#endif

    engine.load(QUrl(QStringLiteral("qrc:/gallery/main.qml")));
    if (engine.rootObjects().isEmpty()) {
        std::fprintf(stderr, "ERROR: Failed to load qrc:/gallery/main.qml\n");
        return 2;
    }

    QObject* rootObj = engine.rootObjects().first();
    auto* win = qobject_cast<QQuickWindow*>(rootObj);
    if (!win) {
        std::fprintf(stderr, "ERROR: Root object is not a QQuickWindow\n");
        return 3;
    }

    if (captureDir.isEmpty()) {
        return app.exec();
    }

    QDir().mkpath(captureDir);

    std::vector<CaptureStep> steps;
    if (captureSuite == QLatin1String("hidpi")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 4, 0, "aether-m4-hidpi-150-shell-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 1, 1, 0, "aether-m4-hidpi-150-controls-light.png" },
        };
    } else if (captureSuite == QLatin1String("comm")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 2, 0, "aether-gallery-v2-comm-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 2, 0, "aether-gallery-v2-comm-light.png" },
        };
    } else if (captureSuite == QLatin1String("toast")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 2, 1, "aether-gallery-v2-toast-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 2, 1, "aether-gallery-v2-toast-light.png" },
        };
    } else if (captureSuite == QLatin1String("tooltip")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 2, 2, "aether-gallery-v2-tooltip-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 2, 2, "aether-gallery-v2-tooltip-light.png" },
        };
    } else if (captureSuite == QLatin1String("card")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 0, "aether-gallery-v2-card-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 0, "aether-gallery-v2-card-light.png" },
        };
    } else if (captureSuite == QLatin1String("dialog")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 1, "aether-gallery-v2-dialog-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 3, "aether-gallery-v2-dialog-light.png" },
        };
    } else if (captureSuite == QLatin1String("drawer")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 2, "aether-gallery-v2-drawer-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 4, "aether-gallery-v2-drawer-light.png" },
        };
    } else if (captureSuite == QLatin1String("divider")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 5, "aether-gallery-v2-divider-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 5, "aether-gallery-v2-divider-light.png" },
        };
    } else if (captureSuite == QLatin1String("listitem")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 6, "aether-gallery-v2-listitem-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 6, "aether-gallery-v2-listitem-light.png" },
        };
    } else if (captureSuite == QLatin1String("splitview")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 7, "aether-gallery-v2-splitview-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 7, "aether-gallery-v2-splitview-light.png" },
        };
    } else if (captureSuite == QLatin1String("scrollview")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 8, "aether-gallery-v2-scrollview-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 8, "aether-gallery-v2-scrollview-light.png" },
        };
    } else if (captureSuite == QLatin1String("tabbar")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 4, 1, "aether-gallery-v2-tabbar-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 4, 1, "aether-gallery-v2-tabbar-light.png" },
        };
    } else if (captureSuite == QLatin1String("navrail")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 4, 2, "aether-gallery-v2-navrail-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 4, 2, "aether-gallery-v2-navrail-light.png" },
        };
    } else if (captureSuite == QLatin1String("appshell")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 4, 3, "aether-gallery-v2-appshell-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 4, 3, "aether-gallery-v2-appshell-light.png" },
        };
    } else if (captureSuite == QLatin1String("datatable")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 4, 4, "aether-gallery-v2-datatable-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 4, 4, "aether-gallery-v2-datatable-light.png" },
        };
    } else if (captureSuite == QLatin1String("checkradio")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 5, 1, "aether-gallery-v2-checkradio-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 5, 1, "aether-gallery-v2-checkradio-light.png" },
        };
    } else if (captureSuite == QLatin1String("switch")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 5, 3, "aether-gallery-v2-switch-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 5, 3, "aether-gallery-v2-switch-light.png" },
        };
    } else if (captureSuite == QLatin1String("slider")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 5, 4, "aether-gallery-v2-slider-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 5, 4, "aether-gallery-v2-slider-light.png" },
        };
    } else if (captureSuite == QLatin1String("tag")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 5, 5, "aether-gallery-v2-tag-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 5, 5, "aether-gallery-v2-tag-light.png" },
        };
    } else if (captureSuite == QLatin1String("menu")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 5, 6, "aether-gallery-v2-menu-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 5, 6, "aether-gallery-v2-menu-light.png" },
        };
    } else if (captureSuite == QLatin1String("textfield")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 6, 1, "aether-gallery-v2-textfield-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 6, 1, "aether-gallery-v2-textfield-light.png" },
        };
    } else if (captureSuite == QLatin1String("spinbox")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 6, 2, "aether-gallery-v2-spinbox-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 6, 2, "aether-gallery-v2-spinbox-light.png" },
        };
    } else if (captureSuite == QLatin1String("combobox")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 6, 3, "aether-gallery-v2-combobox-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 6, 3, "aether-gallery-v2-combobox-light.png" },
        };
    } else if (captureSuite == QLatin1String("formfield")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 6, 4, "aether-gallery-v2-formfield-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 6, 4, "aether-gallery-v2-formfield-light.png" },
        };
    } else if (captureSuite == QLatin1String("datetime")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 6, 5, "aether-gallery-v2-datetime-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 6, 5, "aether-gallery-v2-datetime-light.png" },
        };
    } else if (captureSuite == QLatin1String("p0_inputs")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 6, 6, "aether-gallery-v2-p0_inputs-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 6, 6, "aether-gallery-v2-p0_inputs-light.png" },
        };
    } else if (captureSuite == QLatin1String("p0_overlays")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 2, 6, "aether-gallery-v2-p0_overlays-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 2, 6, "aether-gallery-v2-p0_overlays-light.png" },
        };
    } else if (captureSuite == QLatin1String("p0_containers")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 10, "aether-gallery-v2-p0_containers-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 10, "aether-gallery-v2-p0_containers-light.png" },
        };
    } else if (captureSuite == QLatin1String("p1_nav")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 4, 6, "aether-gallery-v2-p1_nav-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 4, 6, "aether-gallery-v2-p1_nav-light.png" },
            { true,  1, 0.0, "#2563EB", false, 0, 4, 5, "aether-gallery-v2-p1_nav_palette-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 4, 5, "aether-gallery-v2-p1_nav_palette-light.png" },
        };
    } else if (captureSuite == QLatin1String("p1_controls")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 5, 7, "aether-gallery-v2-p1_controls-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 5, 7, "aether-gallery-v2-p1_controls-light.png" },
        };
    } else if (captureSuite == QLatin1String("p1_ergonomics")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 6, 7, "aether-gallery-v2-p1_ergonomics-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 6, 7, "aether-gallery-v2-p1_ergonomics-light.png" },
        };
    } else if (captureSuite == QLatin1String("p1_actions")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 1, 2, "aether-gallery-v2-p1_actions-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 1, 2, "aether-gallery-v2-p1_actions-light.png" },
        };
    } else if (captureSuite == QLatin1String("p1_feedback")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 2, 7, "aether-gallery-v2-p1_feedback-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 2, 7, "aether-gallery-v2-p1_feedback-light.png" },
        };
    } else if (captureSuite == QLatin1String("p1_composition")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 11, "aether-gallery-v2-p1_composition-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 11, "aether-gallery-v2-p1_composition-light.png" },
        };
    } else if (captureSuite == QLatin1String("expressive")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 1, 3, "aether-gallery-v2-expressive-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 1, 3, "aether-gallery-v2-expressive-light.png" },
            { true,  1, 0.0, "#2563EB", false, 0, 1, 0, "aether-gallery-v2-buttons-adaptive-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 1, 0, "aether-gallery-v2-buttons-adaptive-light.png" },
        };
    } else if (captureSuite == QLatin1String("m1_touch")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 0, 1, "aether-gallery-v2-m1_touch-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 0, 1, "aether-gallery-v2-m1_touch-light.png" },
        };
    } else if (captureSuite == QLatin1String("m2_nav")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 4, 7, "aether-gallery-v2-m2_nav-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 4, 7, "aether-gallery-v2-m2_nav-light.png" },
        };
    } else if (captureSuite == QLatin1String("m3_mobile")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 1, 4,  "aether-gallery-v2-m3_fab-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 1, 4,  "aether-gallery-v2-m3_fab-light.png" },
            { true,  1, 0.0, "#2563EB", false, 0, 3, 12, "aether-gallery-v2-m3_sheet-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 12, "aether-gallery-v2-m3_sheet-light.png" },
            { true,  1, 0.0, "#2563EB", false, 0, 3, 13, "aether-gallery-v2-m3_actionsheet-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 13, "aether-gallery-v2-m3_actionsheet-light.png" },
        };
    } else if (captureSuite == QLatin1String("m4_mobile")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 14, "aether-gallery-v2-m4_gestures-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 14, "aether-gallery-v2-m4_gestures-light.png" },
            { true,  1, 0.0, "#2563EB", false, 0, 3, 15, "aether-gallery-v2-m4_carousel_zoom-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 15, "aether-gallery-v2-m4_carousel_zoom-light.png" },
            { true,  1, 0.0, "#2563EB", false, 0, 5, 8,  "aether-gallery-v2-m4_wheelpicker-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 5, 8,  "aether-gallery-v2-m4_wheelpicker-light.png" },
        };
    } else if (captureSuite == QLatin1String("v66_polish")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 4, 8,  "aether-gallery-v2-v66_nav_detail_medium-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 4, 8,  "aether-gallery-v2-v66_nav_detail_medium-light.png" },
            { true,  1, 0.0, "#2563EB", false, 0, 5, 8,  "aether-gallery-v2-m4_wheelpicker-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 5, 8,  "aether-gallery-v2-m4_wheelpicker-light.png" },
        };
    } else if (captureSuite == QLatin1String("v71_layout")) {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 3, 16, "aether-gallery-v2-v71_layout-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 3, 16, "aether-gallery-v2-v71_layout-light.png" },
            { true,  1, 0.0, "#2563EB", false, 0, 0, 1,  "aether-gallery-v2-v71_foundations_resp-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 0, 0, 1,  "aether-gallery-v2-v71_foundations_resp-light.png" },
        };
    } else {
        steps = {
            { true,  1, 0.0, "#2563EB", false, 0, 1, 0, "aether-gallery-v2-actions-dark.png" },
            { false, 1, 0.0, "#2563EB", false, 1, 5, 0, "aether-gallery-v2-selection-light.png" },
            { true,  1, 0.0, "#0F766E", false, 0, 6, 0, "aether-gallery-v2-inputs-dark.png" },
            { false, 0, 0.0, "#7C3AED", false, 0, 3, 9, "aether-gallery-v2-containment-theme-drawer.png" },
        };
    }

    size_t idx = 0;
    auto runNext = std::make_shared<std::function<void()>>();
    *runNext = [&app, rootObj, win, captureDir, &steps, &idx, runNext, &warningCount]() {
        if (idx >= steps.size()) {
            std::printf("CAPTURE_DONE warnings=%d\n", warningCount);
            std::fflush(stdout);
            QTimer::singleShot(80, &app, &QGuiApplication::quit);
            return;
        }
        const CaptureStep& step = steps[idx];
        const bool invoked = QMetaObject::invokeMethod(
            rootObj,
            "setShowcaseState",
            Q_ARG(bool, step.dark),
            Q_ARG(int, step.density),
            Q_ARG(double, step.contrastLevel),
            Q_ARG(QString, QString::fromLatin1(step.seedHex)),
            Q_ARG(bool, step.simulateSoftware),
            Q_ARG(int, step.springIdx),
            Q_ARG(int, step.pageIdx),
            Q_ARG(int, step.overlayMode)
        );
        win->requestUpdate();
        if (!invoked) {
            std::fprintf(stderr, "ERROR: setShowcaseState invoke failed at step %zu\n", idx);
        }
        auto settledTimer = new QElapsedTimer();
        settledTimer->start();
        auto pollTimer = new QTimer(win);
        pollTimer->setInterval(25);
        QObject::connect(pollTimer, &QTimer::timeout, win,
                         [win, rootObj, captureDir, &steps, &idx, runNext, settledTimer, pollTimer]() {
                             const bool running = rootObj->property("springRunning").toBool();
                             const qint64 elapsed = settledTimer->elapsed();
                             win->requestUpdate();
                             if ((elapsed >= 450 && !running) || elapsed >= 1800) {
                                 pollTimer->stop();
                                 pollTimer->deleteLater();
                                 delete settledTimer;

                                 const CaptureStep& cur = steps[idx];
                                 const QString outPath = QDir(captureDir).filePath(QString::fromLatin1(cur.filename));
                                 const QImage img = win->grabWindow();
                                 const bool saved = img.save(outPath);
                                 std::printf("SAVED %s ok=%d size=%dx%d dpr=%.2f\n",
                                             qPrintable(outPath), saved ? 1 : 0, img.width(), img.height(),
                                             win->devicePixelRatio());
                                 std::fflush(stdout);
                                 ++idx;
                                 QTimer::singleShot(80, win, *runNext);
                             }
                         });
        pollTimer->start();
    };

    QTimer::singleShot(700, win, *runNext);
    return app.exec();
}
