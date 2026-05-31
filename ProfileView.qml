import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: profileRoot
    gradient: Gradient {
        orientation: Gradient.Vertical
        GradientStop { position: 0.0; color: "#1a1f2e" } // Dark Blue-Grey at top
        GradientStop { position: 0.4; color: "#0F1115" } // Fades to your base black
        GradientStop { position: 1.0; color: "#0F1115" }
    }

    // SIGNALS
    signal logoutClicked()
    signal profileUpdated() // Signal to tell parent (Dashboard) to update sidebar

    // --- Modern Palette ---
    readonly property color surfaceColor: "#1E222B"   // Updated: Cool Dark Grey
        readonly property color accentColor: "#00C2FF"
        readonly property color textWhite: "#FFFFFF"
        readonly property color textGrey: "#B3B3B3"
        readonly property color dangerRed: "#e91429"

    // 1. DATA MODEL
    property var inboxModel: []

    // 2. REFRESH FUNCTIONS
    function refreshInbox() {
        var data = authBackend.getInbox()
        if (data) {
            inboxModel = data
        }
    }

    function refreshProfileUI() {
        // Force update the text elements by reading from backend again
        userNameDisplay.text = authBackend.currentUserName
        userInitials.text = authBackend.currentUserName.charAt(0).toUpperCase()

    }

    // 3. TRIGGERS
    Component.onCompleted: refreshInbox()
    onVisibleChanged: if (visible) refreshInbox()

    property bool isEditing: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 24

        // ==========================================
        // HEADER: AVATAR & INFO
        // ==========================================
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 16

            // Avatar Container
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 120; Layout.preferredHeight: 120
                radius: 60
                // Background color shows when the image is not loaded
                color: surfaceColor
                border.color: accentColor
                border.width: 2

                // The Avatar Image
                Image {
                    id: avatarImage
                    source: "assets/icons/avatar.png"
                    // Fill the entire parent rectangle
                    anchors.fill: parent
                    // Crop the image to fill the aspect ratio without distorting
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                    smooth: true

                    // This masks the image into a perfect circle matching the parent's radius
                    layer.enabled: true
                }

                // Fallback Initials
                Text {
                    id: userInitials
                    text: authBackend.currentUserName.charAt(0).toUpperCase()
                    color: textWhite
                    font.bold: true
                    // Slightly larger font for better visibility
                    font.pixelSize: 52
                    anchors.centerIn: parent
                    // Only show the initials if the image failed to load or is not ready
                    visible: avatarImage.status !== Image.Ready
                }
            }

            // Text Details
            ColumnLayout {
                spacing: 4
                Text {
                    id: userNameDisplay
                    text: authBackend.currentUserName
                    color: textWhite
                    font.bold: true
                    font.pixelSize: 28
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: authBackend.getPlaylistCount() + " Playlists • Music Lover"
                    color: textGrey
                    font.pixelSize: 14
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // Divider
        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: "#333" }

        // ==========================================
        // USER DETAILS FORM
        // ==========================================
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 16

            // --- Read Only View ---
            GridLayout {
                visible: !isEditing
                columns: 2
                rowSpacing: 10
                columnSpacing: 10
                Layout.fillWidth: true

                Text { text: "Username"; color: textGrey; font.pixelSize: 12 }
                Text {
                    // Bind to userNameDisplay.text so it updates automatically when we call refreshProfileUI()
                    text: userNameDisplay.text
                    color: textWhite
                    font.pixelSize: 16
                    font.bold: true
                    Layout.fillWidth: true
                }

                Text { text: "Password"; color: textGrey; font.pixelSize: 12 }
                Text {
                    text: "••••••••"
                    color: textWhite
                    font.pixelSize: 16
                    font.bold: true
                    Layout.fillWidth: true
                }
            }

            // --- Edit Mode View ---
            ColumnLayout {
                visible: isEditing
                Layout.fillWidth: true
                spacing: 12

                TextField {
                    id: newUsernameField
                    placeholderText: "New Username"
                    color: textWhite
                    Layout.fillWidth: true
                    background: Rectangle {
                        color: surfaceColor; radius: 4; border.color: newUsernameField.activeFocus ? accentColor : "transparent"
                    }
                }

                TextField {
                    id: oldPassField
                    placeholderText: "Current Password (Required)"
                    color: textWhite
                    echoMode: TextInput.Password
                    Layout.fillWidth: true
                    background: Rectangle {
                        color: surfaceColor; radius: 4; border.color: oldPassField.activeFocus ? accentColor : "transparent"
                    }
                }
                TextField {
                    id: newPassField
                    placeholderText: "New Password (Optional)"
                    color: textWhite
                    echoMode: TextInput.Password
                    Layout.fillWidth: true
                    background: Rectangle {
                        color: surfaceColor; radius: 4; border.color: newPassField.activeFocus ? accentColor : "transparent"
                    }
                }
            }

            // Status Message
            Text {
                id: statusMsg
                text: ""
                visible: text !== ""
                Layout.alignment: Qt.AlignHCenter
                font.pixelSize: 13
            }

            // Edit / Save Button
            Button {
                id: editProfileBtn
                text: isEditing ? "Save Changes" : "Edit Profile"
                Layout.fillWidth: true
                Layout.preferredHeight: 40

                background: Rectangle {
                    color: isEditing ? accentColor : surfaceColor
                    radius: 20
                    border.color: isEditing ? "transparent" : "#555"
                    border.width: 1
                }
                contentItem: Text {
                    text: editProfileBtn.text
                    color: isEditing ? "black" : textWhite
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    if (!isEditing) {
                        // --- SWITCH TO EDIT MODE ---
                        isEditing = true
                        statusMsg.text = ""
                        // Pre-fill
                        newUsernameField.text = authBackend.currentUserName
                    } else {
                        // --- SAVE CHANGES ---

                        // 1. Validation
                        if (oldPassField.text === "") {
                            statusMsg.text = "Current Password is required."
                            statusMsg.color = dangerRed
                            return
                        }

                        // 2. Call Backend
                        var success = authBackend.updateProfile(
                            oldPassField.text,
                            newPassField.text,
                            newUsernameField.text
                        )

                        // 3. Handle Result
                        if (success) {
                            statusMsg.text = "Profile Updated Successfully!"
                            statusMsg.color = accentColor
                            isEditing = false

                            oldPassField.text = ""
                            newPassField.text = ""

                            // REFRESH UI IMMEDIATELY
                            refreshProfileUI()
                        } else {
                            statusMsg.text = "Update Failed: Incorrect Password or Username Taken."
                            statusMsg.color = dangerRed
                        }
                    }
                }
            }

            // Cancel Button
            Button {
                id: cancelEditBtn
                visible: isEditing
                text: "Cancel"
                Layout.fillWidth: true
                background: null
                contentItem: Text { text: cancelEditBtn.text; color: textGrey; horizontalAlignment: Text.AlignHCenter }
                onClicked: {
                    isEditing = false
                    statusMsg.text = ""
                    oldPassField.text = ""
                    newPassField.text = ""
                }
            }
        }

        // ==========================================
        // INBOX SECTION
        // ==========================================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            Text {
                text: "Inbox (" + inboxModel.length + ")"
                color: textWhite; font.bold: true; font.pixelSize: 18
            }

            Text {
                visible: inboxModel.length === 0
                text: "No new messages."
                color: textGrey; font.italic: true
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 20
            }

            ListView {
                id: inboxList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: inboxModel
                spacing: 8

                delegate: Rectangle {
                    id: inboxRow
                    width: ListView.view.width
                    height: 72
                    color: "transparent"
                    radius: 6

                    property var parts: modelData.split("|")
                    property string songName: parts[0].trim()
                    property string senderInfo: parts.length > 1 ? parts[1].trim() : "Unknown"
                    property int itemIndex: index

                    Rectangle {
                        anchors.fill: parent
                        color: rowMouseArea.containsMouse ? "#282828" : "transparent"
                        radius: 6
                    }

                    MouseArea {
                        id: rowMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            backend.playSongWithRadio(songName)
                            authBackend.decrementUnreadCount()
                            refreshInbox()
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12; anchors.rightMargin: 12
                        spacing: 16

                        Rectangle {
                            Layout.preferredWidth: 48; Layout.preferredHeight: 48; radius: 4; color: "#333"
                            Image { source: "assets/icons/spotify.png"; anchors.centerIn: parent; width: 24; height: 24; visible: status === Image.Ready; opacity: 0.8 }
                            Text { text: "🎁"; anchors.centerIn: parent; color: textWhite; visible: parent.children[0].status !== Image.Ready }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text { text: songName; color: textWhite; font.bold: true; font.pixelSize: 15; elide: Text.ElideRight; Layout.fillWidth: true }
                            Text { text: senderInfo; color: accentColor; font.pixelSize: 13 }
                        }

                        // Play
                        Button {
                            id: inboxPlayBtn
                            background: null
                            Layout.preferredWidth: 32; Layout.preferredHeight: 32
                            contentItem: Image { id: inboxPlayIcon; source: "assets/icons/play_filled.png"; anchors.centerIn: parent; width: 24; height: 24; visible: status === Image.Ready }
                            Text { text: "▶"; visible: inboxPlayIcon.status !== Image.Ready; color: textWhite; anchors.centerIn: parent }
                            onClicked: { backend.playSongWithRadio(inboxRow.songName); authBackend.decrementUnreadCount(); refreshInbox() }
                        }

                        // Add Playlist
                        Button {
                            id: inboxAddBtn
                            background: null
                            Layout.preferredWidth: 32; Layout.preferredHeight: 32
                            contentItem: Image { id: inboxAddIcon; source: "assets/icons/add-list.png"; anchors.centerIn: parent; width: 20; height: 20; opacity: 0.7; visible: status === Image.Ready }
                            Text { text: "+"; visible: inboxAddIcon.status !== Image.Ready; color: textGrey; anchors.centerIn: parent }
                            onClicked: inboxPlaylistMenu.popup()
                            Menu {
                                id: inboxPlaylistMenu
                                title: "Add to Playlist"
                                Instantiator {
                                    model: authBackend.getUserPlaylistNames()
                                    delegate: MenuItem {
                                        text: modelData
                                        onTriggered: authBackend.addSongToUserPlaylist(modelData, inboxRow.songName)
                                    }
                                    onObjectAdded: (index, object) => inboxPlaylistMenu.insertItem(index, object)
                                    onObjectRemoved: (index, object) => inboxPlaylistMenu.removeItem(object)
                                }
                            }
                        }

                        // Delete
                        Button {
                            id: inboxDeleteBtn
                            background: null
                            Layout.preferredWidth: 32; Layout.preferredHeight: 32
                            contentItem: Text { text: "x"; color: inboxDeleteBtn.hovered ? dangerRed : textGrey; anchors.centerIn: parent; font.bold: true }
                            onClicked: { authBackend.deleteInboxMessage(inboxRow.itemIndex); refreshInbox() }
                        }
                    }
                }
            }
        }

        // Logout
        Button {
            id: logoutBtn
            text: "LOG OUT"
            Layout.fillWidth: true; Layout.preferredHeight: 48; Layout.bottomMargin: 10
            background: Rectangle { color: "transparent"; border.color: dangerRed; border.width: 1; radius: 24; opacity: logoutBtn.down ? 0.7 : 1.0 }
            contentItem: Text { text: logoutBtn.text; color: dangerRed; font.bold: true; font.letterSpacing: 1.5; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            onClicked: { authBackend.logout(); backend.stop(); profileRoot.logoutClicked() }
        }
    }
}
