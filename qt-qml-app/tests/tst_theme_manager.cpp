#include "ThemeManager.h"

#include <QtTest/QtTest>

using namespace chilavu;

class TestThemeManager : public QObject {
    Q_OBJECT

private:
    static void verifyContrast(const QColor &accent, bool darkMode) {
        const QColor canvasBase = darkMode ? QColor(0x0B, 0x0F, 0x17) : QColor(0xF6, 0xF7, 0xF9);
        const QColor surfaceBase = darkMode ? QColor(0x12, 0x17, 0x22) : QColor(0xFF, 0xFF, 0xFF);
        const QColor subtleBase = darkMode ? QColor(0x18, 0x1F, 0x2C) : QColor(0xF8, 0xF9, 0xFA);

        const QColor canvas = ThemeManager::mixColor(canvasBase, accent, 0.04);
        const QColor surface = ThemeManager::mixColor(surfaceBase, accent, darkMode ? 0.045 : 0.025);
        const QColor subtle = ThemeManager::mixColor(subtleBase, accent, darkMode ? 0.06 : 0.045);

        QVERIFY(ThemeManager::contrastRatio(accent, canvas) >= 4.5);
        QVERIFY(ThemeManager::contrastRatio(accent, surface) >= 4.5);
        QVERIFY(ThemeManager::contrastRatio(accent, subtle) >= 4.5);
    }

private slots:
    void testBuiltInPalettesMeetContrast() {
        const QStringList ids = {
            QStringLiteral("cobalt"),
            QStringLiteral("teal"),
            QStringLiteral("sage"),
            QStringLiteral("indigo")
        };
        for (const QString &id : ids) {
            for (const bool dark : { false, true }) {
                const AccentRamp ramp = ThemeManager::builtInRamp(id, dark);
                verifyContrast(ramp.accent, dark);
                QVERIFY(ThemeManager::contrastRatio(ramp.accent, ramp.onAccent) >= 4.5);
            }
        }
    }

    void testSystemAccentRampReferenceVectors() {
        const QList<QColor> vectors = {
            QColor(QStringLiteral("#2563EB")),
            QColor(QStringLiteral("#FBC02D")),
            QColor(QStringLiteral("#E91E63")),
            QColor(QStringLiteral("#4CAF50"))
        };

        for (const QColor &base : vectors) {
            for (const bool dark : { false, true }) {
                const AccentRamp ramp = ThemeManager::deriveAccentRamp(base, dark);
                verifyContrast(ramp.accent, dark);
                QVERIFY(ThemeManager::contrastRatio(ramp.accent, ramp.onAccent) >= 4.5);
            }
        }

        // Yellow must be noticeably darkened in light mode and kept bright in dark mode
        const AccentRamp yellowLight = ThemeManager::deriveAccentRamp(QColor(QStringLiteral("#FBC02D")), false);
        const AccentRamp yellowDark = ThemeManager::deriveAccentRamp(QColor(QStringLiteral("#FBC02D")), true);
        QVERIFY(yellowLight.accent.lightness() < QColor(QStringLiteral("#FBC02D")).lightness());
        QCOMPARE(yellowDark.accent, QColor(QStringLiteral("#FBC02D")));
    }

    void testInvalidSystemAccentFallsBackToCobalt() {
        const AccentRamp blackFallback = ThemeManager::deriveAccentRamp(QColor(0, 0, 0), false);
        const AccentRamp cobaltLight = ThemeManager::builtInRamp(QStringLiteral("cobalt"), false);
        QCOMPARE(blackFallback.accent, cobaltLight.accent);

        const AccentRamp grayFallback = ThemeManager::deriveAccentRamp(QColor(128, 128, 128), true);
        const AccentRamp cobaltDark = ThemeManager::builtInRamp(QStringLiteral("cobalt"), true);
        QCOMPARE(grayFallback.accent, cobaltDark.accent);
    }
};

QTEST_GUILESS_MAIN(TestThemeManager)
#include "tst_theme_manager.moc"
