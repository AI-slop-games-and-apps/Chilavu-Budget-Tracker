#include "BudgetController.h"
#include "ThemeManager.h"

#include <QCoreApplication>
#include <QDebug>
#include <QFont>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlError>
#include <QTimer>

namespace {

void configureMaterialTypography(QGuiApplication &app) {
    const QStringList preferred = {
        QStringLiteral("Roboto"),
        QStringLiteral("Noto Sans"),
        QStringLiteral("Inter"),
        QStringLiteral("Ubuntu"),
        QStringLiteral("Cantarell"),
        QStringLiteral("DejaVu Sans")
    };
    const QStringList available = QFontDatabase::families();
    QFont font = app.font();
    for (const QString &family : preferred) {
        if (available.contains(family, Qt::CaseInsensitive)) {
            font.setFamily(family);
            break;
        }
    }
    font.setPixelSize(14);
    font.setStyleStrategy(QFont::PreferAntialias);
    app.setFont(font);
}

} // namespace

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("Chilavu"));
    app.setOrganizationDomain(QStringLiteral("chilavu.org"));
    app.setApplicationName(QStringLiteral("Chilavu Budget Tracker"));
    app.setApplicationVersion(QStringLiteral("1.0.0"));

    configureMaterialTypography(app);

    const bool smokeTest = app.arguments().contains(QStringLiteral("--smoke-test"));

    // ThemeManager must initialize and apply Qt Quick Controls style BEFORE QQmlApplicationEngine loads QML
    chilavu::ThemeManager themeManager(nullptr);
    themeManager.applyStyle();
    chilavu::ThemeManager::setInstance(&themeManager);

    chilavu::BudgetController budgetController(nullptr);
    chilavu::BudgetController::setInstance(&budgetController);

    QQmlApplicationEngine engine;
    bool hadQmlWarnings = false;

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::warnings,
        &app,
        [&hadQmlWarnings](const QList<QQmlError> &warnings) {
            for (const QQmlError &err : warnings) {
                qCritical().noquote() << "[QML]" << err.toString();
                hadQmlWarnings = true;
            }
        });

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() {
            qCritical() << "[QML] Failed to instantiate root component Chilavu/Main.";
            QCoreApplication::exit(1);
        },
        Qt::QueuedConnection);

    engine.loadFromModule(QStringLiteral("Chilavu"), QStringLiteral("Main"));

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "[QML] No root objects created for Chilavu/Main.";
        return 1;
    }

    if (smokeTest) {
        if (hadQmlWarnings) {
            qCritical() << "[SmokeTest] QML warnings/errors detected while loading Chilavu/Main.";
            return 1;
        }
        qInfo() << "[SmokeTest] Successfully loaded Chilavu/Main with style:" << themeManager.activeStyle();
        QTimer::singleShot(0, &app, &QCoreApplication::quit);
    }

    return app.exec();
}
