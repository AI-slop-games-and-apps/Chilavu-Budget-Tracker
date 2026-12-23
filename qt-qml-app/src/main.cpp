#include "BudgetController.h"
#include "ThemeManager.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("Chilavu"));
    app.setOrganizationDomain(QStringLiteral("chilavu.org"));
    app.setApplicationName(QStringLiteral("Chilavu Budget Tracker"));
    app.setApplicationVersion(QStringLiteral("1.0.0"));

    // ThemeManager must initialize and apply Qt Quick Controls style BEFORE QQmlApplicationEngine loads QML
    chilavu::ThemeManager themeManager;
    themeManager.applyStyle();
    chilavu::ThemeManager::setInstance(&themeManager);

    chilavu::BudgetController budgetController;
    chilavu::BudgetController::setInstance(&budgetController);

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule(QStringLiteral("Chilavu"), QStringLiteral("Main"));

    return app.exec();
}
