#include "ColorMath.h"
#include "ColorPalette.h"
#include "CommandModel.h"
#include "DoubleSpinHelper.h"
#include "Enums.h"
#include "ExpressiveShapePainter.h"
#include "FontRegistry.h"
#include "Haptics.h"
#include "KeySequenceCapture.h"
#include "LayoutMetrics.h"
#include "PaletteEngine.h"
#include "SortFilterProxyModel.h"
#include "SpringBehavior.h"
#include "SpringSolver.h"
#include "StandardTreeModel.h"
#include "Theme.h"
#include "ThemeScope.h"
#include "ToastQueueModel.h"
#include "ViewportActivity.h"
#include "WindowChrome.h"

#include <QtCore/QCoreApplication>
#include <QtCore/QEvent>
#include <QtGui/QColor>
#include <QtGui/QGuiApplication>
#include <QtGui/QImage>
#include <QtGui/QKeyEvent>
#include <QtGui/QMouseEvent>
#include <QtGui/QPainter>
#include <QtGui/QPointingDevice>
#include <QtGui/QStandardItemModel>
#include <QtGui/QStyleHints>
#include <QtGui/QTouchEvent>
#include <QtQml/QQmlEngine>
#include <QtQuick/QQuickItem>
#include <QtQuick/QQuickWindow>
#include <QtTest/QSignalSpy>
#include <QtTest/QtTest>
#include <cmath>
#include <vector>

using namespace aether;

class TestAetherCore : public QObject
{
    Q_OBJECT

private slots:
    void paletteBoundaryWcagCompliance()
    {
        const std::vector<QColor> seeds = {
            QColor("#2563EB"), QColor("#000000"), QColor("#FFFFFF"), QColor("#FFFF00"),
            QColor("#808080"), QColor("#0F766E"), QColor("#7C3AED"), QColor("#DC2626"),
            QColor("#D97706"), QColor("#059669"), QColor("#EC4899"), QColor("#06B6D4"),
            QColor("#F97316"), QColor("#84CC16"), QColor("#6366F1"), QColor("#14B8A6"),
            QColor("#F43F5E"), QColor("#1E293B"), QColor("#F8FAFC"), QColor("#3B82F6"),
            QColor("#A855F7")
        };
        const std::vector<double> contrasts = { 0.0, 0.5, 1.0 };
        const std::vector<bool> modes = { false, true };

        ColorPalette palette;
        for (const QColor& seed : seeds) {
            for (bool isDark : modes) {
                for (double contrast : contrasts) {
                    PaletteEngine::populate(palette, seed, isDark, SchemeVariant::TonalSpot, contrast);
                    const double minText = contrast >= 0.99 ? 7.0 : 4.5;

                    QVERIFY2(PaletteEngine::contrastRatio(palette.onSurface(), palette.surface()) >= 7.0,
                             qPrintable(QStringLiteral("onSurface failed on %1").arg(seed.name())));
                    QVERIFY2(PaletteEngine::contrastRatio(palette.onSurfaceVariant(), palette.surface()) >= minText,
                             qPrintable(QStringLiteral("onSurfaceVariant failed on %1").arg(seed.name())));
                    QVERIFY(PaletteEngine::contrastRatio(palette.onPrimary(), palette.primary()) >= minText);
                    QVERIFY(PaletteEngine::contrastRatio(palette.onPrimaryContainer(), palette.primaryContainer()) >= minText);
                    QVERIFY(PaletteEngine::contrastRatio(palette.onInfoContainer(), palette.infoContainer()) >= minText);
                    QVERIFY(PaletteEngine::contrastRatio(palette.onSuccessContainer(), palette.successContainer()) >= minText);
                    QVERIFY(PaletteEngine::contrastRatio(palette.onWarningContainer(), palette.warningContainer()) >= minText);
                    QVERIFY(PaletteEngine::contrastRatio(palette.onDangerContainer(), palette.dangerContainer()) >= minText);
                }
            }
        }
    }

    void springClosedFormCadenceInvariance()
    {
        auto simulate = [](double totalTime, int steps, double duration, double bounce) {
            SpringSolver s;
            s.setSwiftUISpring(duration, bounce);
            s.snapTo(0.0);
            s.setTarget(100.0);
            const double dt = totalTime / static_cast<double>(steps);
            for (int i = 0; i < steps; ++i) {
                s.step(dt);
            }
            return std::pair<double, double>{ s.value(), s.velocity() };
        };

        // 60 Hz vs 120 Hz vs 144 Hz vs 50 ms frame hitch (3 steps of 50ms = 0.15s) over underdamped / critical / overdamped
        for (const auto& cfg : { std::pair{0.22, 0.12}, std::pair{0.32, 0.0}, std::pair{0.28, -0.25} }) {
            const auto r60 = simulate(0.15, 9, cfg.first, cfg.second);
            const auto r120 = simulate(0.15, 18, cfg.first, cfg.second);
            const auto rHitch = simulate(0.15, 3, cfg.first, cfg.second);
            QVERIFY2(std::abs(r60.first - r120.first) < 1e-4, "60Hz vs 120Hz position mismatch");
            QVERIFY2(std::abs(r60.second - r120.second) < 1e-3, "60Hz vs 120Hz velocity mismatch");
            QVERIFY2(std::abs(r60.first - rHitch.first) < 1e-4, "60Hz vs 50ms hitch position mismatch");
        }

        // Mid-flight interruption preserves velocity
        SpringSolver s;
        s.setSwiftUISpring(0.22, 0.12);
        s.snapTo(0.0);
        s.setTarget(100.0);
        for (int i = 0; i < 4; ++i) {
            s.step(1.0 / 60.0);
        }
        const double velBefore = s.velocity();
        QVERIFY(velBefore > 10.0);
        s.setTarget(20.0);
        QCOMPARE(s.velocity(), velBefore);
        QVERIFY(s.running());
    }

    void fontAndIconGlyphRegistry()
    {
        FontRegistry reg;
        reg.ensureInitialized();
        QVERIFY(!reg.uiFontFamily().isEmpty());
        QVERIFY(!reg.monoFontFamily().isEmpty());
        QVERIFY(!reg.iconOutlineFamily().isEmpty());
        QVERIFY(!reg.iconFilledFamily().isEmpty());
        QVERIFY(!iconGlyphFromCode(IconName::Home).isEmpty());
        QVERIFY(!iconGlyphFromCode(IconName::Settings).isEmpty());
        QCOMPARE(iconGlyphFromName(QStringLiteral("settings")), iconGlyphFromCode(IconName::Settings));
        QCOMPARE(iconGlyphFromName(QStringLiteral("CheckCircle")), iconGlyphFromCode(IconName::CheckCircle));
    }

    void newEnumValues()
    {
        QCOMPARE(static_cast<int>(OverlayZ::Drawer), 100);
        QCOMPARE(static_cast<int>(OverlayZ::Dialog), 200);
        QCOMPARE(static_cast<int>(OverlayZ::Popover), 300);
        QCOMPARE(static_cast<int>(OverlayZ::Menu), 400);
        QCOMPARE(static_cast<int>(OverlayZ::CommandPalette), 500);
        QCOMPARE(static_cast<int>(OverlayZ::Toast), 600);
        QCOMPARE(static_cast<int>(OverlayZ::Tooltip), 700);
        QCOMPARE(static_cast<int>(PopoverEdge::Auto), 0);
        QCOMPARE(static_cast<int>(WindowBackdrop::Mica), 1);
        QCOMPARE(static_cast<int>(TableSelectionMode::MultiRow), 2);
        QCOMPARE(static_cast<int>(ColorSpace::HCT), 1);
        QCOMPARE(static_cast<int>(SkeletonVariant::Circle), 2);
    }

    void doubleSpinHelperBehavior()
    {
        DoubleSpinHelper helper;
        const QString formatted = helper.formatValue(-0.0001, 2, false);
        QVERIFY(!formatted.startsWith(QLatin1Char('-')));
        QVERIFY(formatted.contains(QLatin1String("00")));

        const QVariantMap num = helper.parseInput(QStringLiteral("  42.5 "), false);
        QVERIFY(num.value(QStringLiteral("ok")).toBool());
        QCOMPARE(num.value(QStringLiteral("value")).toDouble(), 42.5);

        const QVariantMap exprRejected = helper.parseInput(QStringLiteral("10 + 2 * 3"), false);
        QVERIFY(!exprRejected.value(QStringLiteral("ok")).toBool());

        const QVariantMap exprOk = helper.parseInput(QStringLiteral("(10 + 2.5) * 4 - 6 / 2"), true);
        QVERIFY(exprOk.value(QStringLiteral("ok")).toBool());
        QCOMPARE(exprOk.value(QStringLiteral("value")).toDouble(), 47.0);

        const QVariantMap divZero = helper.parseInput(QStringLiteral("5 / 0"), true);
        QVERIFY(!divZero.value(QStringLiteral("ok")).toBool());

        const QVariantMap badParens = helper.parseInput(QStringLiteral("(1 + 2"), true);
        QVERIFY(!badParens.value(QStringLiteral("ok")).toBool());

        const double stepped = helper.stepValue(0.1, 0.2, 1.0, 1, 0.0, 10.0, false);
        QCOMPARE(stepped, 0.3);

        QCOMPARE(helper.stepValue(10.0, 1.0, 1.0, 0, 0.0, 10.0, false), 10.0);
        QCOMPARE(helper.stepValue(10.0, 1.0, 1.0, 0, 0.0, 10.0, true), 0.0);
        QCOMPARE(helper.stepValue(0.0, 1.0, -1.0, 0, 0.0, 10.0, true), 10.0);
    }

    void toastQueueModelLifecycle()
    {
        ToastQueueModel model;
        QCOMPARE(model.maxVisible(), 4);
        QCOMPARE(model.rowCount(), 0);

        QSignalSpy countSpy(&model, &ToastQueueModel::countChanged);
        QSignalSpy changedSpy(&model, &QAbstractItemModel::dataChanged);

        const int id1 = model.enqueue(QStringLiteral("Saved"), QStringLiteral("File saved"), Tone::Success, 3000, QString(), QStringLiteral("save-key"));
        QCOMPARE(model.rowCount(), 1);
        QCOMPARE(countSpy.count(), 1);

        const int id1Dup = model.enqueue(QStringLiteral("Saved again"), QStringLiteral("File saved x2"), Tone::Success, 3500, QStringLiteral("Open"), QStringLiteral("save-key"));
        QCOMPARE(id1Dup, id1);
        QCOMPARE(model.rowCount(), 1);
        QCOMPARE(changedSpy.count(), 1);
        QCOMPARE(model.data(model.index(0, 0), ToastQueueModel::RepeatCountRole).toInt(), 2);
        QCOMPARE(model.data(model.index(0, 0), ToastQueueModel::TitleRole).toString(), QStringLiteral("Saved again"));

        model.setMaxVisible(2);
        const int id2 = model.enqueue(QStringLiteral("Two"), QStringLiteral("Msg 2"), Tone::Info, 4000, QString(), QString());
        const int id3 = model.enqueue(QStringLiteral("Three"), QStringLiteral("Msg 3"), Tone::Warning, 4000, QString(), QString());
        QCOMPARE(model.rowCount(), 2);
        QCOMPARE(model.data(model.index(0, 0), ToastQueueModel::ToastIdRole).toInt(), id2);
        QCOMPARE(model.data(model.index(1, 0), ToastQueueModel::ToastIdRole).toInt(), id3);

        QVERIFY(!model.dismiss(id1));
        QVERIFY(model.dismiss(id2));
        QCOMPARE(model.rowCount(), 1);

        model.clearAll();
        QCOMPARE(model.rowCount(), 0);
    }

    void windowChromeOffscreenSafe()
    {
        WindowChrome chrome;
        QVERIFY(chrome.frameless());
        QVERIFY(chrome.syncColorScheme());
        QCOMPARE(chrome.backdrop(), static_cast<int>(WindowBackdrop::None));
        QVERIFY(!chrome.qwindowkitActive());
        QCOMPARE(chrome.titleBarHeight(), 38);

        QQuickWindow win;
        chrome.setTargetWindow(&win);
        chrome.setBackdrop(static_cast<int>(WindowBackdrop::Mica));
        chrome.applyThemeColorScheme(false);
        const Qt::ColorScheme lightScheme = QGuiApplication::styleHints()->colorScheme();
        if (QGuiApplication::platformName() == QLatin1String("offscreen")) {
            QVERIFY(lightScheme == Qt::ColorScheme::Light || lightScheme == Qt::ColorScheme::Unknown);
        } else {
            QCOMPARE(lightScheme, Qt::ColorScheme::Light);
        }
        chrome.applyThemeColorScheme(true);
        const Qt::ColorScheme darkScheme = QGuiApplication::styleHints()->colorScheme();
        if (QGuiApplication::platformName() == QLatin1String("offscreen")) {
            QVERIFY(darkScheme == Qt::ColorScheme::Dark || darkScheme == Qt::ColorScheme::Unknown);
        } else {
            QCOMPARE(darkScheme, Qt::ColorScheme::Dark);
        }

        chrome.startMove();
        chrome.startResize(Qt::LeftEdge | Qt::TopEdge);
        chrome.toggleMaximize();
        chrome.minimize();
        chrome.closeWindow();
    }

    void sortFilterProxyModelFilteringAndSorting()
    {
        QStandardItemModel src;
        src.setItemRoleNames({
            {Qt::DisplayRole, QByteArrayLiteral("display")},
            {Qt::UserRole + 1, QByteArrayLiteral("name")},
            {Qt::UserRole + 2, QByteArrayLiteral("role")}
        });

        auto addRow = [&](const QString& name, const QString& role) {
            auto* item = new QStandardItem(name);
            item->setData(name, Qt::UserRole + 1);
            item->setData(role, Qt::UserRole + 2);
            src.appendRow(item);
        };
        addRow(QStringLiteral("Charlie"), QStringLiteral("Designer"));
        addRow(QStringLiteral("Alice"), QStringLiteral("Engineer"));
        addRow(QStringLiteral("Bob"), QStringLiteral("Product Manager"));

        SortFilterProxyModel proxy;
        proxy.setSourceModel(&src);
        QCOMPARE(proxy.count(), 3);

        proxy.sortByColumn(0, true);
        QCOMPARE(proxy.rowObject(0).value(QStringLiteral("name")).toString(), QStringLiteral("Alice"));
        QCOMPARE(proxy.mapRowToSource(0), 1);

        proxy.setFilterText(QStringLiteral("engineer"));
        QCOMPARE(proxy.count(), 1);
        QCOMPARE(proxy.rowObject(0).value(QStringLiteral("name")).toString(), QStringLiteral("Alice"));

        proxy.setFilterText(QString());
        proxy.sortByColumn(0, false);
        QCOMPARE(proxy.rowObject(0).value(QStringLiteral("name")).toString(), QStringLiteral("Charlie"));
    }

    void commandModelFuzzyAndGrouping()
    {
        CommandModel model;
        model.loadCommands({
            QVariantMap{
                {QStringLiteral("id"), QStringLiteral("file.save")},
                {QStringLiteral("title"), QStringLiteral("Save File")},
                {QStringLiteral("subtitle"), QStringLiteral("Write changes")},
                {QStringLiteral("group"), QStringLiteral("File")},
                {QStringLiteral("shortcut"), QStringLiteral("Ctrl+S")},
                {QStringLiteral("keywords"), QStringLiteral("persist")}
            },
            QVariantMap{
                {QStringLiteral("id"), QStringLiteral("nav.goto")},
                {QStringLiteral("title"), QStringLiteral("Go To Definition")},
                {QStringLiteral("subtitle"), QStringLiteral("Jump to symbol")},
                {QStringLiteral("group"), QStringLiteral("Navigation")},
                {QStringLiteral("shortcut"), QStringLiteral("F12")},
                {QStringLiteral("keywords"), QStringLiteral("jump")}
            },
            QVariantMap{
                {QStringLiteral("id"), QStringLiteral("file.open")},
                {QStringLiteral("title"), QStringLiteral("Open File")},
                {QStringLiteral("subtitle"), QStringLiteral("Browse files")},
                {QStringLiteral("group"), QStringLiteral("File")},
                {QStringLiteral("shortcut"), QStringLiteral("Ctrl+O")},
                {QStringLiteral("keywords"), QStringLiteral("load")}
            }
        });

        // Groups: File (header + 2 items) then Navigation (header + 1 item) = 5 rows
        QCOMPARE(model.rowCount(), 5);
        QVERIFY(model.data(model.index(0, 0), CommandModel::IsGroupHeaderRole).toBool());
        QCOMPARE(model.data(model.index(0, 0), CommandModel::TitleRole).toString(), QStringLiteral("File"));
        QCOMPARE(model.firstSelectableRow(), 1);
        QCOMPARE(model.nextSelectableRow(2, 1), 4);  // skips Navigation header at row 3
        QCOMPARE(model.nextSelectableRow(4, -1), 2); // skips Navigation header backwards

        // Frecency boost brings Open File above Save File within File group
        model.recordExecution(QStringLiteral("file.open"));
        QCOMPARE(model.data(model.index(1, 0), CommandModel::CommandIdRole).toString(), QStringLiteral("file.open"));

        // Fuzzy subsequence match ("gtd" -> "Go To Definition")
        model.setQuery(QStringLiteral("gtd"));
        QCOMPARE(model.rowCount(), 2);
        QVERIFY(model.data(model.index(0, 0), CommandModel::IsGroupHeaderRole).toBool());
        QCOMPARE(model.data(model.index(1, 0), CommandModel::CommandIdRole).toString(), QStringLiteral("nav.goto"));

        model.clearCommands();
        QCOMPARE(model.rowCount(), 0);
        QCOMPARE(model.firstSelectableRow(), -1);
    }

    void standardTreeModelHierarchy()
    {
        StandardTreeModel tree;
        const QModelIndex rootA = tree.addRoot(QStringLiteral("a"), QStringLiteral("src"), QStringLiteral("Folder"), QStringLiteral("folder"), QStringLiteral("2"));
        QVERIFY(rootA.isValid());
        QCOMPARE(tree.rowCount(), 1);
        QVERIFY(!tree.hasChildren(rootA));

        const QModelIndex child1 = tree.addChild(rootA, QStringLiteral("a1"), QStringLiteral("main.cpp"), QStringLiteral("C++"), QStringLiteral("code"), QString());
        QVERIFY(child1.isValid());
        QVERIFY(tree.hasChildren(rootA));
        QCOMPARE(tree.parent(child1), rootA);
        QCOMPARE(tree.parent(rootA), QModelIndex());
        QCOMPARE(tree.data(child1, StandardTreeModel::TitleRole).toString(), QStringLiteral("main.cpp"));
        QCOMPARE(tree.data(child1, StandardTreeModel::NodeIdRole).toString(), QStringLiteral("a1"));

        tree.loadFromVariantList({
            QVariantMap{
                {QStringLiteral("id"), QStringLiteral("r1")},
                {QStringLiteral("title"), QStringLiteral("Root 1")},
                {QStringLiteral("children"), QVariantList{
                    QVariantMap{{QStringLiteral("id"), QStringLiteral("c1")}, {QStringLiteral("title"), QStringLiteral("Child 1")}}
                }}
            }
        });
        QCOMPARE(tree.rowCount(), 1);
        const QModelIndex loadedRoot = tree.index(0, 0);
        QCOMPARE(tree.rowCount(loadedRoot), 1);
        QCOMPARE(tree.data(tree.index(0, 0, loadedRoot), StandardTreeModel::TitleRole).toString(), QStringLiteral("Child 1"));

        tree.clear();
        QCOMPARE(tree.rowCount(), 0);
    }

    void colorMathConversionsAndWcag()
    {
        ColorMath math;
        const QColor seed(QStringLiteral("#2563EB"));

        const QVariantMap hsv = math.colorToHsv(seed);
        const QColor fromHsv = math.hsvToColor(
            hsv.value(QStringLiteral("h")).toDouble(),
            hsv.value(QStringLiteral("s")).toDouble(),
            hsv.value(QStringLiteral("v")).toDouble(),
            hsv.value(QStringLiteral("a")).toDouble());
        QVERIFY(std::abs(fromHsv.red() - seed.red()) <= 1);
        QVERIFY(std::abs(fromHsv.green() - seed.green()) <= 1);
        QVERIFY(std::abs(fromHsv.blue() - seed.blue()) <= 1);

        const QVariantMap grayHsv = math.colorToHsv(QColor(128, 128, 128));
        QCOMPARE(grayHsv.value(QStringLiteral("h")).toDouble(), 0.0);

        const QVariantMap hct = math.colorToHct(seed);
        const QColor fromHct = math.hctToColor(
            hct.value(QStringLiteral("h")).toDouble(),
            hct.value(QStringLiteral("c")).toDouble(),
            hct.value(QStringLiteral("t")).toDouble());
        QVERIFY(std::abs(fromHct.red() - seed.red()) <= 2);
        QVERIFY(std::abs(fromHct.green() - seed.green()) <= 2);
        QVERIFY(std::abs(fromHct.blue() - seed.blue()) <= 2);

        QCOMPARE(math.toHex(seed, false), QStringLiteral("#2563EB"));
        QCOMPARE(math.toHex(QColor(0x25, 0x63, 0xEB, 0x80), true), QStringLiteral("#802563EB"));

        const QVariantMap parsed = math.parseHex(QStringLiteral("2563eb"));
        QVERIFY(parsed.value(QStringLiteral("ok")).toBool());
        QCOMPARE(parsed.value(QStringLiteral("color")).value<QColor>(), seed);
        QVERIFY(!math.parseHex(QStringLiteral("#GGGGGG")).value(QStringLiteral("ok")).toBool());

        QVERIFY(math.contrastRatio(QColor(Qt::white), QColor(Qt::black)) > 20.9);
        QCOMPARE(math.wcagGrade(QColor(Qt::white), QColor(Qt::black)), QStringLiteral("AAA"));
        QCOMPARE(math.wcagGrade(QColor(Qt::white), QColor(Qt::white)), QStringLiteral("Fail"));
    }

    void keySequenceCaptureRecording()
    {
        QQuickWindow win;
        win.resize(240, 80);
        win.show();
        QVERIFY(QTest::qWaitForWindowExposed(&win));
        win.requestActivate();

        KeySequenceCapture capture(win.contentItem());
        capture.setSize(QSizeF(240, 80));
        QSignalSpy editedSpy(&capture, &KeySequenceCapture::sequenceEdited);
        QSignalSpy conflictSpy(&capture, &KeySequenceCapture::conflictCheckRequested);
        QSignalSpy cancelSpy(&capture, &KeySequenceCapture::recordingCancelled);

        capture.startRecording();
        QVERIFY(capture.recording());
        QVERIFY(capture.hasActiveFocus());

        QKeyEvent shortcutOverride(QEvent::ShortcutOverride, Qt::Key_W, Qt::ControlModifier);
        shortcutOverride.ignore();
        QCoreApplication::sendEvent(&win, &shortcutOverride);
        QVERIFY(shortcutOverride.isAccepted());

        QTest::keyPress(&win, Qt::Key_Control);
        QCOMPARE(capture.previewText(), QStringLiteral("Ctrl + ..."));
        QTest::keyRelease(&win, Qt::Key_Control);
        QCOMPARE(capture.previewText(), QString());

        QTest::keyClick(&win, Qt::Key_Escape);
        QVERIFY(!capture.recording());
        QCOMPARE(cancelSpy.count(), 1);

        capture.startRecording();
        QTest::keyClick(&win, Qt::Key_K, Qt::ControlModifier);
        QVERIFY(!capture.recording());
        QCOMPARE(capture.sequence(), QStringLiteral("Ctrl+K"));
        QCOMPARE(editedSpy.count(), 1);
        QCOMPARE(conflictSpy.count(), 1);

        capture.startRecording();
        QTest::keyClick(&win, Qt::Key_Backspace);
        QVERIFY(!capture.recording());
        QVERIFY(capture.sequence().isEmpty());
        QCOMPARE(editedSpy.count(), 2);
        QCOMPARE(editedSpy.last().at(0).toString(), QString());
    }

    void themeScopeSyncFromPropagatesAcrossDetachedParent()
    {
        QQuickItem scopeOwner;
        QQuickItem anchor(&scopeOwner);
        QQuickItem overlayPopup;

        ThemeScope* ownerScope = qobject_cast<ThemeScope*>(
            qmlAttachedPropertiesObject<ThemeScope>(&scopeOwner, true));
        QVERIFY(ownerScope != nullptr);
        ownerScope->setColorMode(ThemeMode::Light);
        ownerScope->setAccentSeed(QColor(QStringLiteral("#DC2626")));
        ownerScope->setDensity(Density::Compact);
        ownerScope->setContrastLevel(0.75);

        ThemeScope* popupScope = qobject_cast<ThemeScope*>(
            qmlAttachedPropertiesObject<ThemeScope>(&overlayPopup, true));
        QVERIFY(popupScope != nullptr);
        QVERIFY(popupScope->effectiveDark()); // detached popup initially inherits dark global Theme

        popupScope->syncFrom(&anchor);
        QCOMPARE(popupScope->colorMode(), ThemeMode::Light);
        QVERIFY(!popupScope->effectiveDark());
        QCOMPARE(popupScope->accentSeed(), QColor(QStringLiteral("#DC2626")));
        QCOMPARE(popupScope->density(), Density::Compact);
        QCOMPARE(popupScope->contrastLevel(), 0.75);
        QVERIFY(popupScope->colors() != Theme::instance()->colors());
        QVERIFY(popupScope->metrics() != Theme::instance()->metrics());
    }

    void expressiveShapePainterRendersAndContains()
    {
        const int shapes[] = {
            ExpressiveShapeType::Circle,
            ExpressiveShapeType::Squircle,
            ExpressiveShapeType::Cookie4,
            ExpressiveShapeType::Cookie7,
            ExpressiveShapeType::Cookie9,
            ExpressiveShapeType::Cookie12,
            ExpressiveShapeType::Clover,
            ExpressiveShapeType::SoftBurst
        };

        for (int shapeType : shapes) {
            ExpressiveShapePainter painter;
            painter.setSize(QSizeF(120, 120));
            painter.setContentInset(20.0);
            painter.setFromShape(ExpressiveShapeType::Circle);
            painter.setShape(shapeType);
            painter.setMorphProgress(1.0);
            painter.setShapeRotation(15.0);
            painter.setFillColor(QColor(QStringLiteral("#2563EB")));
            painter.setGlowEnabled(true);
            painter.setGlowColor(QColor(QStringLiteral("#2563EB")));
            painter.setGlowRadius(16.0);
            painter.setGlowOpacity(0.5);
            painter.setTopSpecularEnabled(true);
            painter.setTopSpecularOpacity(0.8);

            QVERIFY(painter.containsShapePoint(60.0, 60.0));
            QVERIFY(!painter.containsShapePoint(2.0, 2.0));

            QImage img(120, 120, QImage::Format_ARGB32_Premultiplied);
            img.fill(Qt::transparent);
            QPainter qp(&img);
            painter.paint(&qp);
            qp.end();

            // Center pixel must be filled and exterior glow halo outside silhouette must contain non-zero alpha
            QVERIFY(qAlpha(img.pixel(60, 60)) > 200);
            int maxExteriorGlowAlpha = 0;
            for (int px = 6; px < 58; ++px) {
                if (!painter.containsShapePoint(static_cast<double>(px), 60.0))
                    maxExteriorGlowAlpha = std::max(maxExteriorGlowAlpha, qAlpha(img.pixel(px, 60)));
            }
            QVERIFY(maxExteriorGlowAlpha > 0);
        }
    }

    void testResponsiveLayoutMetrics()
    {
        QCOMPARE(LayoutMetrics::classifyWidth(0.0), WindowSizeClass::Compact);
        QCOMPARE(LayoutMetrics::classifyWidth(599.9), WindowSizeClass::Compact);
        QCOMPARE(LayoutMetrics::classifyWidth(600.0), WindowSizeClass::Medium);
        QCOMPARE(LayoutMetrics::classifyWidth(839.9), WindowSizeClass::Medium);
        QCOMPARE(LayoutMetrics::classifyWidth(840.0), WindowSizeClass::Expanded);
        QCOMPARE(LayoutMetrics::classifyWidth(1199.9), WindowSizeClass::Expanded);
        QCOMPARE(LayoutMetrics::classifyWidth(1200.0), WindowSizeClass::Large);
        QCOMPARE(LayoutMetrics::classifyWidth(1599.9), WindowSizeClass::Large);
        QCOMPARE(LayoutMetrics::classifyWidth(1600.0), WindowSizeClass::ExtraLarge);

        LayoutMetrics metrics;
        metrics.setViewportWidth(390.0);
        metrics.setViewportHeight(844.0);
        QCOMPARE(metrics.sizeClass(), WindowSizeClass::Compact);
        QVERIFY(metrics.isCompact());
        QVERIFY(!metrics.isMedium());
        QVERIFY(!metrics.isExpanded());
        QVERIFY(!metrics.isLarge());
        QVERIFY(!metrics.isExtraLarge());
        QVERIFY(metrics.isPortrait());
        QCOMPARE(metrics.gridColumns(), 4);
        QCOMPARE(metrics.pageMargin(), 16);
        QCOMPARE(metrics.gutter(), 8);
        QCOMPARE(metrics.maxContentWidth(), 0);
        QCOMPARE(metrics.sizeClassName(), QStringLiteral("Compact"));

        metrics.setViewportWidth(720.0);
        metrics.setViewportHeight(600.0);
        QCOMPARE(metrics.sizeClass(), WindowSizeClass::Medium);
        QVERIFY(!metrics.isPortrait());
        QCOMPARE(metrics.gridColumns(), 8);
        QCOMPARE(metrics.pageMargin(), 24);
        QCOMPARE(metrics.gutter(), 16);
        QCOMPARE(metrics.maxContentWidth(), 0);
        QCOMPARE(metrics.sizeClassName(), QStringLiteral("Medium"));

        metrics.setViewportWidth(1320.0);
        QCOMPARE(metrics.sizeClass(), WindowSizeClass::Large);
        QCOMPARE(metrics.gutter(), 24);
        QCOMPARE(metrics.maxContentWidth(), 1080);

        metrics.setViewportWidth(1680.0);
        QCOMPARE(metrics.sizeClass(), WindowSizeClass::ExtraLarge);
        QVERIFY(metrics.isExtraLarge());
        QCOMPARE(metrics.gutter(), 24);
        QCOMPARE(metrics.maxContentWidth(), 1160);
        QCOMPARE(metrics.sizeClassName(), QStringLiteral("ExtraLarge"));

        metrics.setSafeAreaBottom(-10.0);
        QCOMPARE(metrics.safeAreaBottom(), 0.0);
        metrics.setSafeAreaBottom(24.0);
        QCOMPARE(metrics.effectiveBottomInset(), 24.0);
        QVERIFY(!metrics.keyboardVisible());

        metrics.setKeyboardHeight(260.0);
        QVERIFY(metrics.keyboardVisible());
        QCOMPARE(metrics.effectiveBottomInset(), 260.0);

        metrics.setKeyboardHeight(0.0);
        QVERIFY(!metrics.keyboardVisible());
        QCOMPARE(metrics.effectiveBottomInset(), 24.0);
    }

    void testHybridInputModalityAndHaptics()
    {
        Theme* theme = Theme::instance();
        QVERIFY(theme != nullptr);
        theme->resetResponsiveSimulation();
        theme->setDensity(Density::Standard);

        QCOMPARE(theme->inputModality(), InputModality::Mouse);
        QVERIFY(!theme->touchActive());
        QVERIFY(!theme->hoverSuppressed());
        QCOMPARE(theme->dragThreshold(), 6);

        QPointingDevice touchDev(QStringLiteral("sim-touch"),
                                 9901,
                                 QInputDevice::DeviceType::TouchScreen,
                                 QPointingDevice::PointerType::Finger,
                                 QInputDevice::Capability::Position,
                                 5,
                                 0);
        QTouchEvent touchEv(QEvent::TouchBegin, &touchDev);
        QVERIFY(!theme->eventFilter(nullptr, &touchEv));
        QCOMPARE(theme->inputModality(), InputModality::Touch);
        QVERIFY(theme->touchActive());
        QVERIFY(theme->hoverSuppressed());
        QCOMPARE(theme->dragThreshold(), 12);

        // Synthesized / touch-sourced mouse move must NOT flip Touch back to Mouse
        QMouseEvent synthMouseEv(QEvent::MouseMove,
                                 QPointF(12, 12),
                                 QPointF(12, 12),
                                 Qt::NoButton,
                                 Qt::NoButton,
                                 Qt::NoModifier,
                                 &touchDev);
        theme->eventFilter(nullptr, &synthMouseEv);
        QCOMPARE(theme->inputModality(), InputModality::Touch);

        // Real primary mouse event flips back to Mouse
        QMouseEvent realMouseEv(QEvent::MouseMove,
                                QPointF(24, 24),
                                QPointF(24, 24),
                                Qt::NoButton,
                                Qt::NoButton,
                                Qt::NoModifier,
                                QPointingDevice::primaryPointingDevice());
        theme->eventFilter(nullptr, &realMouseEv);
        QCOMPARE(theme->inputModality(), InputModality::Mouse);
        QVERIFY(!theme->touchActive());
        QCOMPARE(theme->dragThreshold(), 6);

        // autoDensityOnTouch saves pre-touch density and restores it when Mouse returns
        theme->setDensity(Density::Compact);
        theme->setAutoDensityOnTouch(true);
        theme->eventFilter(nullptr, &touchEv);
        QCOMPARE(theme->density(), Density::Touch);
        theme->eventFilter(nullptr, &realMouseEv);
        QCOMPARE(theme->density(), Density::Compact);

        // Simulated viewport & keyboard overrides
        theme->setSimulatedViewportWidth(390.0);
        theme->setSimulatedViewportHeight(844.0);
        QVERIFY(theme->isCompact());
        QVERIFY(theme->isPortrait());
        theme->setSimulatedKeyboardHeight(280.0);
        QVERIFY(theme->keyboardVisible());
        QCOMPARE(theme->keyboardHeight(), 280.0);

        theme->resetResponsiveSimulation();
        theme->setDensity(Density::Standard);
        QVERIFY(!theme->keyboardVisible());
        QCOMPARE(theme->inputModality(), InputModality::Mouse);

        // Haptics singleton test
        Haptics* haptics = Haptics::instance();
        QVERIFY(haptics != nullptr);
        haptics->setEnabled(true);
        haptics->resetCounters();
        QCOMPARE(haptics->triggerCount(), 0);

        QSignalSpy triggeredSpy(haptics, &Haptics::triggered);
        haptics->trigger(HapticStyle::Success);
        QCOMPARE(haptics->triggerCount(), 1);
        QCOMPARE(haptics->lastStyle(), HapticStyle::Success);
        QCOMPARE(haptics->lastStyleName(), QStringLiteral("Success"));
        QCOMPARE(triggeredSpy.count(), 1);

        haptics->setEnabled(false);
        haptics->trigger(HapticStyle::Error);
        QCOMPARE(haptics->triggerCount(), 1);

        haptics->setEnabled(true);
        haptics->resetCounters();
    }

    void viewportActivityAndThemePause()
    {
        Theme* theme = Theme::instance();
        QVERIFY(theme != nullptr);
        QVERIFY(theme->pauseAnimationsWhenHidden());

        QQuickWindow win;
        win.resize(320, 240);
        win.show();
        QVERIFY(QTest::qWaitForWindowExposed(&win));

        QQuickItem item(win.contentItem());
        item.setPosition(QPointF(20.0, 20.0));
        item.setSize(QSizeF(80.0, 40.0));

        auto* attached = qobject_cast<ViewportActivity*>(
            qmlAttachedPropertiesObject<ViewportActivity>(&item, true));
        QVERIFY(attached != nullptr);
        QVERIFY(attached->inViewport());
        QVERIFY(attached->active());

        // Hidden item pauses animations
        item.setVisible(false);
        QVERIFY(!attached->inViewport());
        QVERIFY(!attached->active());

        // Visible again -> active
        item.setVisible(true);
        QVERIFY(attached->inViewport());
        QVERIFY(attached->active());

        // Moved well outside window + margin (64px) -> inactive
        item.setY(240.0 + attached->margin() + 20.0);
        QVERIFY(!attached->inViewport());
        QVERIFY(!attached->active());

        // Global opt-out keeps animations active even off-screen
        theme->setPauseAnimationsWhenHidden(false);
        QVERIFY(!attached->inViewport());
        QVERIFY(attached->active());

        theme->setPauseAnimationsWhenHidden(true);
        QVERIFY(!attached->active());

        // Moved back inside margin -> active
        item.setY(10.0);
        QVERIFY(attached->inViewport());
        QVERIFY(attached->active());
    }

    void springBehaviorNativeAndTrimMemory()
    {
        Theme* theme = Theme::instance();
        QVERIFY(theme != nullptr);
        const bool origReduce = theme->reduceMotion();
        theme->setReduceMotion(false);

        SpringBehavior sb;
        QCOMPARE(sb.solver(), static_cast<SpringSolver*>(&sb));
        QCOMPARE(sb.preset(), QStringLiteral("microSnappy"));

        sb.snapTo(0.0);
        QVERIFY(!sb.running());
        sb.setTargetValue(1.0);
        QVERIFY(sb.running());

        QVERIFY(QTest::qWaitFor([&sb]() { return !sb.running(); }, 1500));
        QVERIFY(std::abs(sb.value() - 1.0) < 0.01);

        theme->setReduceMotion(true);
        sb.setTargetValue(0.25);
        QVERIFY(!sb.running());
        QVERIFY(std::abs(sb.value() - 0.25) < 1e-6);

        theme->setReduceMotion(origReduce);
        theme->trimMemory(nullptr);
    }
};

QTEST_MAIN(TestAetherCore)
#include "tst_aether_core.moc"
