import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: libraryRoot
    gradient: Gradient {
        orientation: Gradient.Vertical
        GradientStop { position: 0.0; color: "#1a1f2e" } // Dark Blue-Grey at top
        GradientStop { position: 0.4; color: "#0F1115" } // Fades to your base black
        GradientStop { position: 1.0; color: "#0F1115" }
    }

    // 1. PROPERTY: Which playlist are we looking at? ("" means All Songs)
    property string currentPlaylist: ""

    // 2. Data Model
    property var libraryModel: []

    // 3. Refresh Function
    function refresh() {
        if (currentPlaylist === "") {
            libraryModel = backend.getAllTitles()
        } else {
            libraryModel = authBackend.getSongsInPlaylist(currentPlaylist)
        }
    }

    // 4. Load on Startup & Visible
    Component.onCompleted: refresh()
    onVisibleChanged: if (visible) refresh()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 30 // Increased margin slightly for "breathing room"
        spacing: 24

        // --- HEADER ---
        RowLayout {
            spacing: 24

            // Big Icon
            Rectangle {
                Layout.preferredWidth: 160; Layout.preferredHeight: 160 // Slightly larger header
                radius: 8 // Softened corners
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    // UPDATED: Blue Gradient to match logo
                    GradientStop { position: 0.0; color: "#00388c" }
                    GradientStop { position: 1.0; color: "#00c2ff" }
                }
                Text { text: "❤️"; font.pixelSize: 60; anchors.centerIn: parent }

                // Shadow/Depth effect
                layer.enabled: true
            }

            // Text Info
            ColumnLayout {
                Layout.alignment: Qt.AlignBottom // Aligns text to bottom of art
                spacing: 8

                Text { text: "PLAYLIST"; color: "white"; font.pixelSize: 12; font.bold: true }

                // DYNAMIC TITLE
                Text {
                    text: currentPlaylist === "" ? "Liked Songs" : currentPlaylist
                    color: "white"; font.bold: true; font.pixelSize: 64 // Bigger, bolder title
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Text {
                    text: "User • " + libraryModel.length + " songs";
                    color: "#b3b3b3"; font.pixelSize: 14; font.bold: true
                }
            }
        }

        // --- ACTION BAR (MODERNIZED) ---
        RowLayout {
            spacing: 32 // More space between Play and Add
            Layout.topMargin: 10
            Layout.fillWidth: true

            // 1. Modern Play Button
            Button {
                id: playBtn
                Layout.preferredWidth: 56
                Layout.preferredHeight: 56

                // Animation: Scale up on hover, shrink on press
                scale: down ? 0.95 : (hovered ? 1.05 : 1.0)
                Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutQuad } }

                background: Rectangle {
                    radius: width / 2
                    color: "#00C2FF" // UPDATED: Electric Blue
                }

                contentItem: Text {
                    text: "▶"
                    font.pixelSize: 24
                    color: "white" // Changed to white for better contrast on blue
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    // Slight visual tweak to center the triangle perfectly
                    leftPadding: 4
                }

                onClicked: {
                    if (libraryModel.length > 0) {
                        backend.playPlaylist(libraryModel, libraryModel[0])
                    }
                }

                // Cursor hand
                hoverEnabled: true
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.NoButton }
            }

            // 2. Modern "Add Songs" Pill Button
            Button {
                id: addBtn
                visible: currentPlaylist !== ""
                Layout.preferredHeight: 32

                background: Rectangle {
                    color: "transparent"
                    // Border turns white on hover, grey otherwise
                    border.color: addBtn.hovered ? "white" : "#727272"
                    border.width: 1
                    radius: 20

                    // Smooth color transition
                    Behavior on border.color { ColorAnimation { duration: 150 } }
                }

                contentItem: RowLayout {
                    spacing: 8
                    anchors.centerIn: parent

                    // Simple text "Plus" icon until you have real icons
                    Text {
                        text: "+"
                        color: addBtn.hovered ? "white" : "#b3b3b3"
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Text {
                        text: "Add Songs"
                        color: addBtn.hovered ? "white" : "#b3b3b3"
                        font.bold: true
                        font.pixelSize: 12
                        font.capitalization: Font.AllUppercase
                    }
                }

                // Click interaction
                onClicked: addSongPopup.open()

                // Cursor hand
                hoverEnabled: true
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.NoButton }
            }

            Item { Layout.fillWidth: true } // Spacer pushes everything left
        }

        // --- THE SONG LIST ---
        ListView {
            id: playlistView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: libraryModel
            spacing: 0 // Modern lists usually have 0 spacing but use padding inside delegates

            delegate: Rectangle {
                id: songRow
                width: playlistView.width
                height: 56
                color: "transparent"
                radius: 4

                // Hover Effect
                Rectangle {
                    anchors.fill: parent
                    color: "#ffffff"
                    opacity: mouseArea.containsMouse ? 0.1 : 0.0
                    radius: 4
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: backend.playPlaylist(libraryModel, modelData)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 16

                    // --- 1. DRAG HANDLE (Original Functionality Restored) ---
                    Text {
                        text: "☰"
                        // UPDATED: Blue on press
                        color: dragArea.pressed ? "#00C2FF" : "#b3b3b3"
                        font.pixelSize: 18

                        // Reverted to your original logic
                        visible: mouseArea.containsMouse

                        MouseArea {
                            id: dragArea
                            width: 30; height: parent.height
                            anchors.verticalCenter: parent.verticalCenter
                            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                            onPressed: {
                                playlistView.interactive = false
                                dragGhost.text = modelData
                                dragGhost.visible = true
                            }
                            onPositionChanged: (mouse) => {
                                var pos = mapToItem(libraryRoot, mouse.x, mouse.y)
                                dragGhost.x = pos.x + 10; dragGhost.y = pos.y - 20
                            }
                            onReleased: (mouse) => {
                                playlistView.interactive = true
                                dragGhost.visible = false
                                var listPos = mapToItem(playlistView, mouse.x, mouse.y)
                                var targetIndex = playlistView.indexAt(10, listPos.y + playlistView.contentY)
                                if (targetIndex !== -1 && targetIndex !== index) {
                                    authBackend.moveSongInPlaylist(currentPlaylist, index, targetIndex)
                                    refresh()
                                }
                            }
                        }
                    }

                    // Index
                    Text {
                        text: index + 1
                        color: "#b3b3b3"; font.pixelSize: 14
                        Layout.preferredWidth: 20
                        visible: !mouseArea.containsMouse
                    }

                    // Song Title / Info
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            text: modelData
                            // UPDATED: Blue on hover
                            color: mouseArea.containsMouse ? "#00C2FF" : "white"
                            font.pixelSize: 16
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            // Ask the backend for the artist corresponding to this song title
                            text: backend.getSongArtist(modelData)
                            color: "#b3b3b3"; font.pixelSize: 13
                        }
                    }

                    // --- 2. REMOVE BUTTON (Fixed Loop with Opacity) ---
                    Button {
                        id: dltbtn

                        // FIX 1: Always visible to layout engine if playlist is valid
                        visible: currentPlaylist !== ""

                        // FIX 2: Toggle opacity instead of visibility to prevent the flickering loop
                        opacity: dltbtn.hovered ? 1.0 : (mouseArea.containsMouse ? 0.7 : 0.0)
                        Behavior on opacity { NumberAnimation { duration: 150 } }

                        background: null
                        Layout.preferredWidth: 30

                        contentItem: Text {
                            text: "✕"
                            font.pixelSize: 16
                            color: dltbtn.hovered ? "#e91429" : "#b3b3b3" // Keep Red for Delete
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: {
                            authBackend.removeSongFromPlaylist(currentPlaylist, index)
                            refresh()
                        }
                    }
                }
            }
        }
    }

    // --- POPUP and DRAG GHOST (Kept same logic, just minor styling) ---
    // --- POPUP: Add Songs to Playlist ---
    Popup {
        id: addSongPopup
        anchors.centerIn: parent
        width: 300; height: 400
        modal: true; focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            color: "#1E222B" // UPDATED: Cool Dark Grey Background
            radius: 8
            border.color: "#0F1115"
            border.width: 1
        }

        // FIX 1: REFRESH DATA WHEN OPENED
        onOpened: {
            allSongsList.model = backend.getAllTitles()
        }

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 20; spacing: 15

            Text {
                text: "Add to Playlist"
                color: "white"
                font.bold: true
                font.pixelSize: 18
                Layout.alignment: Qt.AlignHCenter
            }

            ListView {
                id: allSongsList // FIX 2: Added ID so we can target it
                Layout.fillWidth: true; Layout.fillHeight: true
                clip: true

                // Initial load
                model: backend.getAllTitles()

                delegate: ItemDelegate {
                    id: allSongsDelegate
                    width: ListView.view.width
                    text: modelData
                    contentItem: Text {
                        text: modelData
                        color: "white"
                        font.pixelSize: 14
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        // UPDATED: Cool grey on hover/press
                        color: allSongsDelegate.down ? "#2A2F3B" : "transparent"
                    }
                    onClicked: {
                        authBackend.addSongToUserPlaylist(currentPlaylist, modelData);
                        refresh(); // Refresh background view
                        addSongPopup.close()
                    }
                }
            }

            Button {
                text: "Cancel"
                Layout.fillWidth: true
                contentItem: Text {
                    text: "Cancel"
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                }
                background: Rectangle {
                    color: "transparent"
                    border.color: "#555"
                    radius: 20
                }
                onClicked: addSongPopup.close()
            }
        }
    }

    Rectangle {
        id: dragGhost
        visible: false; width: 250; height: 50
        color: "#282828"; radius: 4; opacity: 0.9; z: 100
        property string text: ""
        Text { text: parent.text; color: "white"; font.bold: true; anchors.centerIn: parent }
    }
}
