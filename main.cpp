#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QIcon>

#include "src/logic/musicmanager.h"
#include "src/logic/usermanager.h"

int main(int argc, char *argv[])
{
    QQuickStyle::setStyle("Basic");

    QGuiApplication app(argc, argv);
    app.setApplicationName("AlgoRythm");
    app.setApplicationDisplayName("AlgoRythm");

    app.setWindowIcon(QIcon(":/qt/qml/AlgoRythm/assets/icons/spotify.png"));

    MusicManager myManager;
    UserManager userManager;

    QQmlApplicationEngine engine;

    engine.rootContext()->setContextProperty("backend", &myManager);
    engine.rootContext()->setContextProperty("authBackend", &userManager);

    const QUrl url("qrc:/qt/qml/AlgoRythm/Pivot.qml");
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, []() { QCoreApplication::exit(-1); },
                     Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}
