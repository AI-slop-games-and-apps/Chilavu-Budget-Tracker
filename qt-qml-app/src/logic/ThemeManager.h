#pragma once

#include <QColor>
#include <QObject>
#include <QString>
#include <QStringList>
#include <QtQml/qqmlregistration.h>

class QJSEngine;
class QQmlEngine;

namespace chilavu {

struct AccentRamp {
    QColor accent;
    QColor pressed;
    QColor tonal;
    QColor border;
    QColor onAccent;
};

class ThemeManager : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QString themeMode READ themeMode WRITE setThemeMode NOTIFY themeChanged)
    Q_PROPERTY(QString accentId READ accentId WRITE setAccentId NOTIFY themeChanged)
    Q_PROPERTY(bool effectiveDarkMode READ effectiveDarkMode NOTIFY themeChanged)

    Q_PROPERTY(QColor accentColor READ accentColor NOTIFY themeChanged)
    Q_PROPERTY(QColor accentPressedColor READ accentPressedColor NOTIFY themeChanged)
    Q_PROPERTY(QColor accentTonalColor READ accentTonalColor NOTIFY themeChanged)
    Q_PROPERTY(QColor accentBorderColor READ accentBorderColor NOTIFY themeChanged)
    Q_PROPERTY(QColor onAccentColor READ onAccentColor NOTIFY themeChanged)

    Q_PROPERTY(QColor canvasColor READ canvasColor NOTIFY themeChanged)
    Q_PROPERTY(QColor surfaceColor READ surfaceColor NOTIFY themeChanged)
    Q_PROPERTY(QColor surfaceSubtleColor READ surfaceSubtleColor NOTIFY themeChanged)
    Q_PROPERTY(QColor surfaceMutedColor READ surfaceMutedColor NOTIFY themeChanged)
    Q_PROPERTY(QColor borderColor READ borderColor NOTIFY themeChanged)
    Q_PROPERTY(QColor borderStrongColor READ borderStrongColor NOTIFY themeChanged)

    Q_PROPERTY(QColor textPrimaryColor READ textPrimaryColor NOTIFY themeChanged)
    Q_PROPERTY(QColor textSecondaryColor READ textSecondaryColor NOTIFY themeChanged)
    Q_PROPERTY(QColor textMutedColor READ textMutedColor NOTIFY themeChanged)

    // Semantic financial & category tokens
    Q_PROPERTY(QColor dangerColor READ dangerColor NOTIFY themeChanged)
    Q_PROPERTY(QColor warningColor READ warningColor NOTIFY themeChanged)
    Q_PROPERTY(QColor successColor READ successColor NOTIFY themeChanged)
    Q_PROPERTY(QColor foodColor READ foodColor NOTIFY themeChanged)
    Q_PROPERTY(QColor travelColor READ travelColor NOTIFY themeChanged)
    Q_PROPERTY(QColor othersColor READ othersColor NOTIFY themeChanged)

    // Platform & Qt Quick Controls style properties
    Q_PROPERTY(QString desktopEnvironment READ desktopEnvironment CONSTANT)
    Q_PROPERTY(QString activeStyle READ activeStyle CONSTANT)
    Q_PROPERTY(QString styleOverride READ styleOverride WRITE setStyleOverride NOTIFY styleSettingsChanged)
    Q_PROPERTY(bool forceMaterial READ forceMaterial WRITE setForceMaterial NOTIFY styleSettingsChanged)
    Q_PROPERTY(QStringList availableStyles READ availableStyles CONSTANT)
    Q_PROPERTY(bool restartRequired READ restartRequired NOTIFY styleSettingsChanged)

public:
    explicit ThemeManager(QObject *parent = nullptr);
    ~ThemeManager() override;

    static void setInstance(ThemeManager *instance);
    static ThemeManager *create(QQmlEngine *qmlEngine, QJSEngine *jsEngine);

    void applyStyle();

    QString themeMode() const { return m_themeMode; }
    void setThemeMode(const QString &mode);

    QString accentId() const { return m_accentId; }
    void setAccentId(const QString &id);

    bool effectiveDarkMode() const;

    Q_INVOKABLE void toggleDarkMode();

    QColor accentColor() const;
    QColor accentPressedColor() const;
    QColor accentTonalColor() const;
    QColor accentBorderColor() const;
    QColor onAccentColor() const;

    QColor canvasColor() const;
    QColor surfaceColor() const;
    QColor surfaceSubtleColor() const;
    QColor surfaceMutedColor() const;
    QColor borderColor() const;
    QColor borderStrongColor() const;

    QColor textPrimaryColor() const;
    QColor textSecondaryColor() const;
    QColor textMutedColor() const;

    QColor dangerColor() const;
    QColor warningColor() const;
    QColor successColor() const;
    QColor foodColor() const;
    QColor travelColor() const;
    QColor othersColor() const;

    QString desktopEnvironment() const { return m_desktopEnvironment; }
    QString activeStyle() const { return m_activeStyle; }

    QString styleOverride() const { return m_styleOverride; }
    void setStyleOverride(const QString &style);

    bool forceMaterial() const { return m_forceMaterial; }
    void setForceMaterial(bool force);

    QStringList availableStyles() const { return m_availableStyles; }
    bool restartRequired() const;

    // Pure color math helpers (also unit tested directly in tst_theme_manager)
    static QColor mixColor(const QColor &base, const QColor &overlay, double weight);
    static double relativeLuminance(const QColor &color);
    static double contrastRatio(const QColor &a, const QColor &b);
    static bool isValidSystemAccent(const QColor &color);
    static AccentRamp deriveAccentRamp(const QColor &baseColor, bool darkMode);
    static AccentRamp builtInRamp(const QString &id, bool darkMode);
    static QString detectDesktopEnvironment();

signals:
    void themeChanged();
    void styleSettingsChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    void loadSettings();
    void saveSettings() const;
    QString resolveStyle() const;
    bool styleAvailable(const QString &styleName) const;
    QStringList detectAvailableStyles() const;
    QColor resolveSystemAccentColor() const;
    AccentRamp currentRamp() const;

    QString m_desktopEnvironment;
    QString m_themeMode = QStringLiteral("system");
    QString m_accentId = QStringLiteral("cobalt");
    QString m_styleOverride = QStringLiteral("auto");
    bool m_forceMaterial = false;
    QString m_activeStyle = QStringLiteral("Material");
    QStringList m_availableStyles;

    static ThemeManager *s_instance;
};

} // namespace chilavu
