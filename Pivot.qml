import QtQuick
import QtQuick.Controls

Window {
    id: appWindow
    visible: true
    width: 1200
    height: 800
    title: "AlgoRythm"
    color: "#121212"

    Loader {
        id: pageLoader
        anchors.fill: parent
        source: "LoginView.qml"
        focus: true
    }

    Connections {
        target: pageLoader.item
        ignoreUnknownSignals: true

        function onLoginSuccess() {
            pageLoader.source = "ModernDashboard.qml"
        }

        function onRequestLogout() {
            pageLoader.source = "LoginView.qml"
        }
    }
}
