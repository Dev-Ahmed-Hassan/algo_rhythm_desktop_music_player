import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: loginView
    gradient: Gradient {
        orientation: Gradient.Vertical
        GradientStop { position: 0.0; color: "#18202c" }
        GradientStop { position: 0.45; color: "#0F1115" }
        GradientStop { position: 1.0; color: "#0F1115" }
    }

    signal loginSuccess()

    property bool isSignUp: false

    readonly property color surfaceColor: "#191e27"
    readonly property color inputColor: "#252b36"
    readonly property color inputHoverColor: "#323846"
    readonly property color accentColor: "#53d9ff"
    readonly property color textWhite: "#FFFFFF"
    readonly property color textGrey: "#B3B3B3"

    Rectangle {
        id: loginCard
        width: 420
        height: contentLayout.implicitHeight + 68
        anchors.centerIn: parent
        color: surfaceColor
        radius: 16
        border.color: "#2b3340"
        border.width: 1

        ColumnLayout {
            id: contentLayout
            anchors.top: parent.top
            anchors.topMargin: 34
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 68
            spacing: 24

            ColumnLayout {
                spacing: 10
                Layout.alignment: Qt.AlignHCenter

                Image {
                    source: "assets/icons/spotify.png"
                    sourceSize.width: 80; sourceSize.height: 80
                    fillMode: Image.PreserveAspectFit
                    Layout.alignment: Qt.AlignHCenter

                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                        border.color: accentColor
                        visible: parent.status !== Image.Ready
                    }
                }

                Text {
                    text: "AlgoRythm"
                    color: textWhite
                    font.bold: true
                    font.pixelSize: 26
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: loginView.isSignUp ? "Create your account" : "Sign in to continue"
                    color: textGrey
                    font.pixelSize: 13
                    Layout.alignment: Qt.AlignHCenter
                }
            }

            ColumnLayout {
                spacing: 16
                Layout.fillWidth: true

                TextField {
                    id: usernameField
                    placeholderText: "Username"
                    Layout.fillWidth: true
                    font.pixelSize: 14
                    color: textWhite
                    leftPadding: 40

                    onTextChanged: statusText.text = ""

                    background: Rectangle {
                        color: usernameField.activeFocus ? inputHoverColor : inputColor
                        radius: 8
                        border.width: 1
                        border.color: usernameField.activeFocus ? accentColor : "transparent"

                        Image {
                            source: "assets/icons/user.png"
                            width: 16; height: 16
                            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 12; opacity: 0.7
                            Rectangle { width: 10; height: 10; color: textGrey; visible: parent.status !== Image.Ready; anchors.centerIn: parent }
                        }
                    }
                }

                TextField {
                    id: passwordField
                    placeholderText: "Password"
                    echoMode: TextInput.Password
                    Layout.fillWidth: true
                    font.pixelSize: 14
                    color: textWhite
                    leftPadding: 40

                    onTextChanged: statusText.text = ""

                    background: Rectangle {
                        color: passwordField.activeFocus ? inputHoverColor : inputColor
                        radius: 8
                        border.width: 1
                        border.color: passwordField.activeFocus ? accentColor : "transparent"

                        Image {
                            source: "assets/icons/lock.png"
                            width: 16; height: 16
                            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 12; opacity: 0.7
                            Rectangle { width: 10; height: 10; color: textGrey; visible: parent.status !== Image.Ready; anchors.centerIn: parent }
                        }
                    }
                }
            }

            // --- Status Message ---
            Text {
                id: statusText
                text: ""
                color: "red"
                font.pixelSize: 13
                visible: text !== ""
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 5
            }

            // --- Primary Action Button (Login OR Signup) ---
            Button {
                id: actionBtn
                // Dynamic Text based on mode
                text: loginView.isSignUp ? "SIGN UP" : "LOG IN"
                Layout.fillWidth: true
                Layout.preferredHeight: 48

                contentItem: Text {
                    text: actionBtn.text
                    color: "black"
                    font.bold: true
                    font.pixelSize: 14
                    font.letterSpacing: 1.2
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: accentColor
                    radius: 24
                    opacity: actionBtn.down ? 0.8 : (actionBtn.hovered ? 0.9 : 1.0)
                }

                onClicked: {
                    // 1. Validation Check for Empty Fields
                    if (usernameField.text.trim() === "" || passwordField.text.trim() === "") {
                        statusText.text = "Please fill in all fields."
                        statusText.color = "red"
                        return // Stop execution here
                    }

                    if (loginView.isSignUp) {
                        // --- SIGN UP LOGIC ---
                        var regSuccess = authBackend.registerUser(usernameField.text.trim(), passwordField.text.trim())

                        if (regSuccess) {
                            statusText.text = "Account Created! Please Log In."
                            statusText.color = accentColor

                            // Switch back to login mode so they can type it in.
                            usernameField.text = "";
                            passwordField.text = "";
                            loginView.isSignUp = false
                        } else {
                            statusText.text = "Username already taken."
                            statusText.color = "red"
                        }
                    } else {
                        // --- LOGIN LOGIC ---
                        var loginSuccessResult = authBackend.loginUser(usernameField.text.trim(), passwordField.text.trim())

                        if (loginSuccessResult) {
                            loginView.loginSuccess()
                        } else {
                            statusText.text = "Invalid Username or Password"
                            statusText.color = "red"
                        }
                    }
                }
            }

            // --- Secondary Action: Toggle Mode ---
            Button {
                id: toggleModeBtn
                // Dynamic Text: Switches based on current mode
                text: loginView.isSignUp ? "Already have an account? Log in" : "Don't have an account? Sign up"
                Layout.fillWidth: true
                Layout.topMargin: 5

                contentItem: Text {
                    text: toggleModeBtn.text
                    color: toggleModeBtn.hovered ? textWhite : textGrey
                    font.pixelSize: 12
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                background: Item {}

                onClicked: {
                    // Toggle the boolean state
                    loginView.isSignUp = !loginView.isSignUp

                    // Clear fields and status message for a clean slate
                    statusText.text = ""
                    usernameField.text = ""
                    passwordField.text = ""
                }
            }
        }
    }
}
