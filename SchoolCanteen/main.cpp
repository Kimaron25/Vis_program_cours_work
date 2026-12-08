#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "datamanager.h"
#include "ordermanager.h"
#include "user.h"
#include "reportmanager.h"

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);

    DataManager dataManager;
    dataManager.loadData();

    // Создаем OrderManager в куче (или в DataManager), чтобы он жил до конца приложения
    OrderManager *orderManager = new OrderManager(&app);

    QQmlApplicationEngine engine;

    // 1. Передаем ВСЕ объекты в QML ДО engine.load()
    engine.rootContext()->setContextProperty("dataManager", &dataManager);
    engine.rootContext()->setContextProperty("categoryModel", dataManager.categoryModel());
    engine.rootContext()->setContextProperty("mealModel", dataManager.mealModel());
    engine.rootContext()->setContextProperty("currentUser", dataManager.currentUser());
    engine.rootContext()->setContextProperty("orderManager", orderManager);

    // 2. Загружаем QML
    const QUrl url(QStringLiteral("qrc:/main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl) QCoreApplication::exit(-1);
    }, Qt::QueuedConnection);
    ReportManager reportManager(&dataManager); // ← Передаем адрес dataManager
    engine.rootContext()->setContextProperty("reportManager", &reportManager);

    engine.load(url);

    QObject::connect(&app, &QGuiApplication::aboutToQuit, &dataManager, &DataManager::saveData);

    return app.exec();
}
