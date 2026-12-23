#include "ThemeManager.h"

#include <QDir>
#include <QEvent>
#include <QGuiApplication>
#include <QJSEngine>
#include <QLibraryInfo>
#include <QPalette>
#include <QQuickStyle>
#include <QSettings>
#include <QStyleHints>

#include <algorithm>
#include <cmath>

namespace chilavu {

ThemeManager *ThemeManager::s_instance = nullptr;

namespace {

constexpr double kMinContrast = 4.5;

bool isValidThemeMode(const QString &mode) {
    return mode == QLatin1String("system") ||
           mode == QLatin1String("light") ||
           mode == QLatin1String("dark");
}

bool isValidAccentId(const QString &id) {
    return id == QLatin1String("system") ||
           id == QLatin1String("cobalt") ||
           id == QLatin1String("teal") ||
           id == QLatin1String("sage") ||
           id == QLatin1String("indigo");
}

double linearizeChannel(double c) {
    return c <= 0.03928 ? (c / 12.92) : std::pow((c + 0.055) / 1.055, 2.4);
}

bool passesSurfaceContrast(const QColor &candidate, bool darkMode) {
    struct SurfaceSpec {
        QColor base;
        double tint;
    };

    const SurfaceSpec lightSpecs[3] = {
        { QColor(0xF6, 0xF7, 0xF9), 0.04 },
        { QColor(0xFF, 0xFF, 0xFF), 0.025 },
        { QColor(0xF8, 0xF9, 0xFA), 0.045 },
    };

    const SurfaceSpec darkSpecs[3] = {
        { QColor(0x0B, 0x0F, 0x17), 0.04 },
        { QColor(0x12, 0x17, 0x22), 0.045 },
        { QColor(0x18, 0x1F, 0x2C), 0.06 },
    };

    const SurfaceSpec *specs = darkMode ? darkSpecs : lightSpecs;
    for (int i = 0; i < 3; ++i) {
        const QColor tinted = ThemeManager::mixColor(specs[i].base, candidate, specs[i].tint);
        if (ThemeManager::contrastRatio(candidate, tinted) < kMinContrast) {
            return false;
        }
    }
    return true;
}

} // namespace

ThemeManager::ThemeManager(QObject *parent)
    : QObject(parent)
    , m_desktopEnvironment(detectDesktopEnvironment())
    , m_availableStyles(detectAvailableStyles())
{
    loadSettings();

    if (qGuiApp) {
        qGuiApp->installEventFilter(this);
        if (auto *hints = qGuiApp->styleHints()) {
            connect(hints, &QStyleHints::colorSchemeChanged, this, [this]() {
                if (m_themeMode == QLatin1String("system")) {
                    emit themeChanged();
                }
            });
        }
    }
}

ThemeManager::~ThemeManager() {
    if (qGuiApp) {
        qGuiApp->removeEventFilter(this);
    }
}

void ThemeManager::setInstance(ThemeManager *instance) {
    s_instance = instance;
}

ThemeManager *ThemeManager::create(QQmlEngine *, QJSEngine *) {
    if (s_instance) {
        QJSEngine::setObjectOwnership(s_instance, QJSEngine::CppOwnership);
        return s_instance;
    }
    auto *fallback = new ThemeManager(nullptr);
    return fallback;
}

void ThemeManager::applyStyle() {
    m_activeStyle = resolveStyle();
    QQuickStyle::setStyle(m_activeStyle);
    QQuickStyle::setFallbackStyle(QStringLiteral("Basic"));
}

void ThemeManager::setThemeMode(const QString &mode) {
    if (!isValidThemeMode(mode) || m_themeMode == mode) {
        return;
    }
    m_themeMode = mode;
    saveSettings();
    emit themeChanged();
}

void ThemeManager::setAccentId(const QString &id) {
    if (!isValidAccentId(id) || m_accentId == id) {
        return;
    }
    m_accentId = id;
    saveSettings();
    emit themeChanged();
}

bool ThemeManager::effectiveDarkMode() const {
    if (m_themeMode == QLatin1String("dark")) {
        return true;
    }
    if (m_themeMode == QLatin1String("light")) {
        return false;
    }

    if (qGuiApp) {
        if (auto *hints = qGuiApp->styleHints()) {
            const auto scheme = hints->colorScheme();
            if (scheme == Qt::ColorScheme::Dark) {
                return true;
            }
            if (scheme == Qt::ColorScheme::Light) {
                return false;
            }
        }
        return qGuiApp->palette().color(QPalette::Window).lightnessF() < 0.5;
    }
    return false;
}

void ThemeManager::toggleDarkMode() {
    setThemeMode(effectiveDarkMode() ? QStringLiteral("light") : QStringLiteral("dark"));
}

AccentRamp ThemeManager::builtInRamp(const QString &id, bool darkMode) {
    if (id == QLatin1String("teal")) {
        if (darkMode) {
            return {
                QColor(0x2D, 0xD4, 0xBF),
                QColor(0x5E, 0xEA, 0xD4),
                QColor(20, 184, 166, 56),
                QColor(45, 212, 191, 115),
                QColor(0x0B, 0x0F, 0x17)
            };
        }
        return {
            QColor(0x0F, 0x76, 0x6E),
            QColor(0x11, 0x5E, 0x59),
            QColor(0xCC, 0xFB, 0xF1),
            QColor(0x99, 0xF6, 0xE4),
            QColor(0xFF, 0xFF, 0xFF)
        };
    }

    if (id == QLatin1String("sage")) {
        if (darkMode) {
            return {
                QColor(0x4A, 0xDE, 0x80),
                QColor(0x86, 0xEF, 0xAC),
                QColor(34, 197, 94, 56),
                QColor(74, 222, 128, 115),
                QColor(0x0B, 0x0F, 0x17)
            };
        }
        return {
            QColor(0x14, 0x7A, 0x39),
            QColor(0x16, 0x65, 0x34),
            QColor(0xDC, 0xFC, 0xE7),
            QColor(0xBB, 0xF7, 0xD0),
            QColor(0xFF, 0xFF, 0xFF)
        };
    }

    if (id == QLatin1String("indigo")) {
        if (darkMode) {
            return {
                QColor(0x81, 0x8C, 0xF8),
                QColor(0xA5, 0xB4, 0xFC),
                QColor(99, 102, 241, 56),
                QColor(129, 140, 248, 115),
                QColor(0x0B, 0x0F, 0x17)
            };
        }
        return {
            QColor(0x4F, 0x46, 0xE5),
            QColor(0x43, 0x38, 0xCA),
            QColor(0xEE, 0xF2, 0xFF),
            QColor(0xC7, 0xD2, 0xFE),
            QColor(0xFF, 0xFF, 0xFF)
        };
    }

    // Default: cobalt
    if (darkMode) {
        return {
            QColor(0x60, 0xA5, 0xFA),
            QColor(0x93, 0xC5, 0xFD),
            QColor(37, 99, 235, 56),
            QColor(96, 165, 250, 115),
            QColor(0x0B, 0x0F, 0x17)
        };
    }
    return {
        QColor(0x25, 0x63, 0xEB),
        QColor(0x1D, 0x4E, 0xD8),
        QColor(0xEF, 0xF6, 0xFF),
        QColor(0xBF, 0xDB, 0xFE),
        QColor(0xFF, 0xFF, 0xFF)
    };
}

AccentRamp ThemeManager::currentRamp() const {
    const bool dark = effectiveDarkMode();
    if (m_accentId == QLatin1String("system")) {
        const QColor sys = resolveSystemAccentColor();
        if (sys.isValid()) {
            return deriveAccentRamp(sys, dark);
        }
        return builtInRamp(QStringLiteral("cobalt"), dark);
    }
    return builtInRamp(m_accentId, dark);
}

QColor ThemeManager::accentColor() const { return currentRamp().accent; }
QColor ThemeManager::accentPressedColor() const { return currentRamp().pressed; }
QColor ThemeManager::accentTonalColor() const { return currentRamp().tonal; }
QColor ThemeManager::accentBorderColor() const { return currentRamp().border; }
QColor ThemeManager::onAccentColor() const { return currentRamp().onAccent; }

QColor ThemeManager::canvasColor() const {
    const bool dark = effectiveDarkMode();
    const QColor base = dark ? QColor(0x0B, 0x0F, 0x17) : QColor(0xF6, 0xF7, 0xF9);
    return mixColor(base, accentColor(), 0.04);
}

QColor ThemeManager::surfaceColor() const {
    const bool dark = effectiveDarkMode();
    const QColor base = dark ? QColor(0x12, 0x17, 0x22) : QColor(0xFF, 0xFF, 0xFF);
    return mixColor(base, accentColor(), dark ? 0.045 : 0.025);
}

QColor ThemeManager::surfaceSubtleColor() const {
    const bool dark = effectiveDarkMode();
    const QColor base = dark ? QColor(0x18, 0x1F, 0x2C) : QColor(0xF8, 0xF9, 0xFA);
    return mixColor(base, accentColor(), dark ? 0.06 : 0.045);
}

QColor ThemeManager::surfaceMutedColor() const {
    const bool dark = effectiveDarkMode();
    const QColor base = dark ? QColor(0x20, 0x29, 0x38) : QColor(0xF1, 0xF3, 0xF5);
    return mixColor(base, accentColor(), dark ? 0.075 : 0.06);
}

QColor ThemeManager::borderColor() const {
    const bool dark = effectiveDarkMode();
    const QColor base = dark ? QColor(0x25, 0x2E, 0x3F) : QColor(0xE4, 0xE7, 0xEC);
    return mixColor(base, accentColor(), dark ? 0.10 : 0.08);
}

QColor ThemeManager::borderStrongColor() const {
    const bool dark = effectiveDarkMode();
    const QColor base = dark ? QColor(0x34, 0x40, 0x55) : QColor(0xCF, 0xD5, 0xDE);
    return mixColor(base, accentColor(), dark ? 0.10 : 0.08);
}

QColor ThemeManager::textPrimaryColor() const {
    return effectiveDarkMode() ? QColor(0xF1, 0xF5, 0xF9) : QColor(0x0F, 0x17, 0x2A);
}

QColor ThemeManager::textSecondaryColor() const {
    return effectiveDarkMode() ? QColor(0xCB, 0xD5, 0xE1) : QColor(0x47, 0x55, 0x69);
}

QColor ThemeManager::textMutedColor() const {
    return effectiveDarkMode() ? QColor(0x94, 0xA3, 0xB8) : QColor(0x64, 0x74, 0x8B);
}

QColor ThemeManager::dangerColor() const {
    return effectiveDarkMode() ? QColor(0xF8, 0x71, 0x71) : QColor(0xDC, 0x26, 0x26);
}

QColor ThemeManager::warningColor() const {
    return effectiveDarkMode() ? QColor(0xFB, 0xBF, 0x24) : QColor(0xB4, 0x53, 0x09);
}

QColor ThemeManager::successColor() const {
    return effectiveDarkMode() ? QColor(0x34, 0xD3, 0x99) : QColor(0x0F, 0x76, 0x6E);
}

QColor ThemeManager::foodColor() const {
    return effectiveDarkMode() ? QColor(0x60, 0xA5, 0xFA) : QColor(0x25, 0x63, 0xEB);
}

QColor ThemeManager::travelColor() const {
    return effectiveDarkMode() ? QColor(0x2D, 0xD4, 0xBF) : QColor(0x0F, 0x76, 0x6E);
}

QColor ThemeManager::othersColor() const {
    return effectiveDarkMode() ? QColor(0xC0, 0x84, 0xFC) : QColor(0x7C, 0x3A, 0xED);
}

void ThemeManager::setStyleOverride(const QString &style) {
    if (m_styleOverride == style) {
        return;
    }
    if (style != QLatin1String("auto") && !m_availableStyles.contains(style)) {
        return;
    }
    m_styleOverride = style;
    saveSettings();
    emit styleSettingsChanged();
}

void ThemeManager::setForceMaterial(bool force) {
    if (m_forceMaterial == force) {
        return;
    }
    m_forceMaterial = force;
    saveSettings();
    emit styleSettingsChanged();
}

bool ThemeManager::restartRequired() const {
    return resolveStyle() != m_activeStyle;
}

QColor ThemeManager::mixColor(const QColor &base, const QColor &overlay, double weight) {
    const double w = std::clamp(weight, 0.0, 1.0);
    const int r = static_cast<int>(std::lround(base.red() * (1.0 - w) + overlay.red() * w));
    const int g = static_cast<int>(std::lround(base.green() * (1.0 - w) + overlay.green() * w));
    const int b = static_cast<int>(std::lround(base.blue() * (1.0 - w) + overlay.blue() * w));
    return QColor(std::clamp(r, 0, 255), std::clamp(g, 0, 255), std::clamp(b, 0, 255));
}

double ThemeManager::relativeLuminance(const QColor &color) {
    const double r = linearizeChannel(color.redF());
    const double g = linearizeChannel(color.greenF());
    const double b = linearizeChannel(color.blueF());
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double ThemeManager::contrastRatio(const QColor &a, const QColor &b) {
    const double lumA = relativeLuminance(a);
    const double lumB = relativeLuminance(b);
    const double lighter = std::max(lumA, lumB);
    const double darker = std::min(lumA, lumB);
    return (lighter + 0.05) / (darker + 0.05);
}

bool ThemeManager::isValidSystemAccent(const QColor &color) {
    if (!color.isValid()) {
        return false;
    }
    if (color.red() == 0 && color.green() == 0 && color.blue() == 0) {
        return false;
    }
    const int sat = color.hslSaturation();
    const int light = color.lightness();
    return sat >= 20 && light >= 35 && light <= 220;
}

AccentRamp ThemeManager::deriveAccentRamp(const QColor &baseColor, bool darkMode) {
    if (!isValidSystemAccent(baseColor)) {
        return builtInRamp(QStringLiteral("cobalt"), darkMode);
    }

    float h = 0.0f;
    float s = 0.0f;
    float l = 0.0f;
    baseColor.getHslF(&h, &s, &l);
    if (h < 0.0f) {
        h = 0.0f;
    }

    double lightnessPct = static_cast<double>(l) * 100.0;
    QColor candidate = baseColor.toRgb();
    bool passed = passesSurfaceContrast(candidate, darkMode);

    const double step = darkMode ? 2.0 : -2.0;
    while (!passed) {
        lightnessPct += step;
        if (lightnessPct < 10.0 || lightnessPct > 90.0) {
            return builtInRamp(QStringLiteral("cobalt"), darkMode);
        }
        candidate = QColor::fromHslF(h, s, static_cast<float>(lightnessPct / 100.0)).toRgb();
        passed = passesSurfaceContrast(candidate, darkMode);
    }

    const QColor white(255, 255, 255);
    const QColor black(0, 0, 0);
    const QColor darkInk(0x0B, 0x0F, 0x17);

    const QColor pressed = darkMode
        ? mixColor(candidate, white, 0.20)
        : mixColor(candidate, black, 0.15);

    QColor tonal = darkMode
        ? QColor(candidate.red(), candidate.green(), candidate.blue(), 56)
        : mixColor(white, candidate, 0.07);

    QColor border = darkMode
        ? QColor(candidate.red(), candidate.green(), candidate.blue(), 115)
        : mixColor(white, candidate, 0.25);

    const QColor onAccent = (contrastRatio(candidate, white) >= contrastRatio(candidate, darkInk))
        ? white
        : darkInk;

    return { candidate, pressed, tonal, border, onAccent };
}

QString ThemeManager::detectDesktopEnvironment() {
#if defined(Q_OS_ANDROID)
    return QStringLiteral("android");
#elif defined(Q_OS_WIN)
    return QStringLiteral("windows");
#elif defined(Q_OS_MACOS)
    return QStringLiteral("macos");
#else
    const QStringList envVars = {
        qEnvironmentVariable("XDG_CURRENT_DESKTOP"),
        qEnvironmentVariable("XDG_SESSION_DESKTOP"),
        qEnvironmentVariable("DESKTOP_SESSION")
    };
    const QString combined = envVars.join(QLatin1Char(':')).toLower();

    if (combined.contains(QLatin1String("cutie"))) {
        return QStringLiteral("cutie");
    }
    if (combined.contains(QLatin1String("kde")) || combined.contains(QLatin1String("plasma"))) {
        return QStringLiteral("kde");
    }
    const QStringList gtkTokens = {
        QStringLiteral("gnome"), QStringLiteral("ubuntu"), QStringLiteral("unity"),
        QStringLiteral("budgie"), QStringLiteral("cinnamon"), QStringLiteral("pantheon"),
        QStringLiteral("mate"), QStringLiteral("xfce"), QStringLiteral("lxde"),
        QStringLiteral("lxqt"), QStringLiteral("phosh")
    };
    for (const QString &tok : gtkTokens) {
        if (combined.contains(tok)) {
            return QStringLiteral("gtk");
        }
    }
    return QStringLiteral("other");
#endif
}

bool ThemeManager::eventFilter(QObject *watched, QEvent *event) {
    if (watched == qGuiApp && event->type() == QEvent::ApplicationPaletteChange) {
        if (m_themeMode == QLatin1String("system") || m_accentId == QLatin1String("system")) {
            emit themeChanged();
        }
    }
    return QObject::eventFilter(watched, event);
}

void ThemeManager::loadSettings() {
    QSettings settings;
    settings.beginGroup(QStringLiteral("appearance"));

    const bool hasNewMode = settings.contains(QStringLiteral("themeMode"));
    if (!hasNewMode &&
        (settings.contains(QStringLiteral("useSystemPalette")) ||
         settings.contains(QStringLiteral("darkTheme")) ||
         settings.contains(QStringLiteral("colorPaletteId")))) {
        // Legacy FitLink migration per THEMING.md Section 2
        const bool useSys = settings.value(QStringLiteral("useSystemPalette"), false).toBool();
        if (useSys) {
            m_themeMode = QStringLiteral("system");
            m_accentId = QStringLiteral("system");
        } else {
            const bool dark = settings.value(QStringLiteral("darkTheme"), false).toBool();
            const QString oldPalette = settings.value(QStringLiteral("colorPaletteId"), QStringLiteral("cobalt")).toString();
            m_themeMode = dark ? QStringLiteral("dark") : QStringLiteral("light");
            m_accentId = isValidAccentId(oldPalette) ? oldPalette : QStringLiteral("cobalt");
        }
        settings.remove(QStringLiteral("useSystemPalette"));
        settings.remove(QStringLiteral("darkTheme"));
        settings.remove(QStringLiteral("colorPaletteId"));
        settings.setValue(QStringLiteral("themeMode"), m_themeMode);
        settings.setValue(QStringLiteral("accentId"), m_accentId);
    } else {
        const QString defaultAccent =
            (m_desktopEnvironment == QLatin1String("cutie") ||
             m_desktopEnvironment == QLatin1String("kde") ||
             m_desktopEnvironment == QLatin1String("gtk"))
            ? QStringLiteral("system")
            : QStringLiteral("cobalt");

        const QString savedMode = settings.value(QStringLiteral("themeMode"), QStringLiteral("system")).toString();
        const QString savedAccent = settings.value(QStringLiteral("accentId"), defaultAccent).toString();
        m_themeMode = isValidThemeMode(savedMode) ? savedMode : QStringLiteral("system");
        m_accentId = isValidAccentId(savedAccent) ? savedAccent : defaultAccent;
    }

    const QString savedStyle = settings.value(QStringLiteral("styleOverride"), QStringLiteral("auto")).toString();
    m_styleOverride = (savedStyle == QLatin1String("auto") || m_availableStyles.contains(savedStyle))
        ? savedStyle
        : QStringLiteral("auto");
    m_forceMaterial = settings.value(QStringLiteral("forceMaterial"), false).toBool();

    settings.endGroup();
}

void ThemeManager::saveSettings() const {
    QSettings settings;
    settings.beginGroup(QStringLiteral("appearance"));
    settings.setValue(QStringLiteral("themeMode"), m_themeMode);
    settings.setValue(QStringLiteral("accentId"), m_accentId);
    settings.setValue(QStringLiteral("styleOverride"), m_styleOverride);
    settings.setValue(QStringLiteral("forceMaterial"), m_forceMaterial);
    settings.endGroup();
}

QString ThemeManager::resolveStyle() const {
#if defined(Q_OS_ANDROID)
    return QStringLiteral("Material");
#else
    if (m_forceMaterial) {
        return QStringLiteral("Material");
    }
    if (m_styleOverride != QLatin1String("auto") && styleAvailable(m_styleOverride)) {
        return m_styleOverride;
    }
    const QString envStyle = qEnvironmentVariable("QT_QUICK_CONTROLS_STYLE").trimmed();
    if (!envStyle.isEmpty() && styleAvailable(envStyle)) {
        return envStyle;
    }
    if (m_desktopEnvironment == QLatin1String("cutie") && styleAvailable(QStringLiteral("Cutie"))) {
        return QStringLiteral("Cutie");
    }
    if (m_desktopEnvironment == QLatin1String("kde")) {
        if (styleAvailable(QStringLiteral("org.kde.desktop"))) {
            return QStringLiteral("org.kde.desktop");
        }
        if (styleAvailable(QStringLiteral("Fusion"))) {
            return QStringLiteral("Fusion");
        }
    }
    return QStringLiteral("Material");
#endif
}

bool ThemeManager::styleAvailable(const QString &styleName) const {
    if (styleName == QLatin1String("Material") || styleName == QLatin1String("Basic")) {
        return true;
    }

    QStringList searchRoots = {
        QLibraryInfo::path(QLibraryInfo::QmlImportsPath),
        QStringLiteral(":/qt-project.org/imports")
    };
    const QString envPaths = qEnvironmentVariable("QML_IMPORT_PATH") + QLatin1Char(':') +
                             qEnvironmentVariable("QML2_IMPORT_PATH");
    for (const QString &p : envPaths.split(QLatin1Char(':'), Qt::SkipEmptyParts)) {
        searchRoots.append(p);
    }

    const QString relPath = styleName.contains(QLatin1Char('.'))
        ? QString(styleName).replace(QLatin1Char('.'), QLatin1Char('/'))
        : QStringLiteral("QtQuick/Controls/") + styleName;

    for (const QString &root : searchRoots) {
        if (QDir(root + QLatin1Char('/') + relPath).exists()) {
            return true;
        }
    }
    return false;
}

QStringList ThemeManager::detectAvailableStyles() const {
    const QStringList candidates = {
        QStringLiteral("Material"),
        QStringLiteral("Basic"),
        QStringLiteral("Fusion"),
        QStringLiteral("Universal"),
        QStringLiteral("Imagine"),
        QStringLiteral("org.kde.desktop"),
        QStringLiteral("Cutie")
    };
    QStringList found;
    for (const QString &c : candidates) {
        if (styleAvailable(c)) {
            found.append(c);
        }
    }
    return found;
}

QColor ThemeManager::resolveSystemAccentColor() const {
    if (!qGuiApp) {
        return QColor();
    }
    const QPalette pal = qGuiApp->palette();
#if QT_VERSION >= QT_VERSION_CHECK(6, 6, 0)
    const QColor accent = pal.color(QPalette::Active, QPalette::Accent);
    if (isValidSystemAccent(accent)) {
        return accent;
    }
#endif
    const QColor highlight = pal.color(QPalette::Active, QPalette::Highlight);
    if (isValidSystemAccent(highlight)) {
        return highlight;
    }
    return QColor();
}

} // namespace chilavu
