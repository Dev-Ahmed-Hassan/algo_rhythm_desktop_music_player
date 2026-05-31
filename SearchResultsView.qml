import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: searchRoot
    gradient: Gradient {
        orientation: Gradient.Vertical
        GradientStop { position: 0.0; color: "#1a1f2e" } // Dark Blue-Grey at top
        GradientStop { position: 0.4; color: "#0F1115" } // Fades to your base black
        GradientStop { position: 1.0; color: "#0F1115" }
    }

    // We need a property to set the data from outside
    property var searchModel: []

    // --- Modern Palette (Cool Blue Theme) ---
        readonly property color surfaceColor: "#1E222B"   // Updated: Cool Dark Grey
        readonly property color accentColor: "#00C2FF"
        readonly property color textWhite: "#FFFFFF"
        readonly property color textGrey: "#B3B3B3"
        readonly property color dangerRed: "#e91429"

    // Helper text if empty
    Text {
        visible: searchModel.length === 0
        text: "Search results will appear here."
        color: textGrey
        font.pixelSize: 16
        anchors.centerIn: parent
    }

    ListView {
        id: resultsList
        anchors.fill: searchRoot
        anchors.margins: 24
        clip: true
        model: searchModel
        spacing: 8

        delegate: Rectangle {
            id: resultRow
            // FIX: Use List ID instead of parent
            width: resultsList.width
            height: 64
            color: "transparent"
            radius: 4

            property bool isHovered: false

            // Hover Background
            Rectangle {
                id: hoverBg
                anchors.fill: resultRow
                color: resultRow.isHovered ? "#282828" : "transparent"
                radius: 4
            }

            MouseArea {
                id: searchMouseArea
                anchors.fill: resultRow
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor

                // Capture title for scope safety
                property string songTitle: modelData

                onEntered: resultRow.isHovered = true
                onExited: resultRow.isHovered = false

                onClicked: (mouse) => {
                    if (mouse.button === Qt.LeftButton) {
                        backend.playSongWithRadio(songTitle)
                    } else if (mouse.button === Qt.RightButton) {
                        searchContextMenu.popup()
                    }
                }

                // --- CONTEXT MENU ---
                Menu {
                    id: searchContextMenu
                    title: "Options"

                    // 1. Popup Background Style
                    background: Rectangle {
                        implicitWidth: 220
                        color: "#282828"
                        border.color: "#121212"
                        radius: 6
                    }

                    // --- ITEM 1: Play Next ---
                    MenuItem {
                        id: playNextItem
                        text: "Play Next"
                        onTriggered: {
                            backend.playNext(searchMouseArea.songTitle)
                            if (typeof queueList !== "undefined") queueList.model = backend.getQueueTitles()
                        }

                        contentItem: RowLayout {
                            spacing: 12
                            // Icon + Fallback
                            Item {
                                Layout.preferredWidth: 18; Layout.preferredHeight: 18
                                Image {
                                    id: iconNext
                                    source: "assets/icons/next.png"
                                    anchors.fill: parent
                                    visible: status === Image.Ready
                                    opacity: 0.9
                                }
                                Text {
                                    text: "⏭"; color: "white"; font.pixelSize: 14;
                                    visible: iconNext.status !== Image.Ready; anchors.centerIn: parent
                                }
                            }
                            // Text
                            Text {
                                text: playNextItem.text
                                color: "white"
                                font.pixelSize: 14
                                Layout.fillWidth: true
                            }
                        }
                        background: Rectangle {
                            implicitHeight: 40
                            color: playNextItem.highlighted ? "#3E3E3E" : "transparent"
                            radius: 4
                        }
                    }

                    // --- ITEM 2: Add to Queue ---
                    MenuItem {
                        id: queueItem
                        text: "Add to Queue"
                        onTriggered: {
                            backend.appendToQueue(searchMouseArea.songTitle)
                            if (typeof queueList !== "undefined") queueList.model = backend.getQueueTitles()
                        }

                        contentItem: RowLayout {
                            spacing: 12
                            // Icon + Fallback
                            Item {
                                Layout.preferredWidth: 18; Layout.preferredHeight: 18
                                Image {
                                    id: iconQueue
                                    source: "assets/icons/queue.png"
                                    anchors.fill: parent
                                    visible: status === Image.Ready
                                    opacity: 0.9
                                }
                                Text {
                                    text: "≣"; color: "white"; font.pixelSize: 14;
                                    visible: iconQueue.status !== Image.Ready; anchors.centerIn: parent
                                }
                            }
                            // Text
                            Text {
                                text: queueItem.text
                                color: "white"
                                font.pixelSize: 14
                                Layout.fillWidth: true
                            }
                        }
                        background: Rectangle {
                            implicitHeight: 40
                            color: queueItem.highlighted ? "#3E3E3E" : "transparent"
                            radius: 4
                        }
                    }

                    MenuSeparator {
                        contentItem: Rectangle { implicitWidth: 200; implicitHeight: 1; color: "#404040" }
                        padding: 6
                    }

                    // --- ITEM 3: Add to Playlist (SUBMENU) ---
                    MenuItem {
                        id: playlistLauncher
                        text: "Add to Playlist"

                        // LOGIC: Open on Click
                        onTriggered: searchPlaylistSubMenu.popup(playlistLauncher.width, 0)

                        // LOGIC: Open on Hover (Standard Side Menu Behavior)
                        hoverEnabled: true

                        // Timer prevents flickering if you mouse over quickly
                        Timer {
                            id: hoverTimer
                            interval: 150 // Small delay for native feel
                            onTriggered: {
                                if (playlistLauncher.hovered && !searchPlaylistSubMenu.visible) {
                                    searchPlaylistSubMenu.popup(playlistLauncher.width, 0)
                                }
                            }
                        }

                        onHoveredChanged: {
                            if (hovered) {
                                hoverTimer.start()
                            } else {
                                hoverTimer.stop()
                            }
                        }

                        // Style the "Button" row
                        contentItem: RowLayout {
                            spacing: 12
                            // Icon + Fallback
                            Item {
                                Layout.preferredWidth: 18; Layout.preferredHeight: 18
                                Image {
                                    id: iconFolder
                                    source: "assets/icons/add.png"
                                    anchors.fill: parent
                                    visible: status === Image.Ready
                                    opacity: 0.9
                                }
                                Text {
                                    text: "📂"; color: "white"; font.pixelSize: 14;
                                    visible: iconFolder.status !== Image.Ready; anchors.centerIn: parent
                                }
                            }
                            // Text
                            Text {
                                text: playlistLauncher.text
                                color: "white"
                                font.pixelSize: 14
                                Layout.fillWidth: true
                            }
                            // Arrow indicator
                            Text { text: "›"; color: "#b3b3b3"; font.pixelSize: 18 }
                        }

                        // Style the "Button" background
                        background: Rectangle {
                            implicitHeight: 40
                            color: playlistLauncher.highlighted ? "#3E3E3E" : "transparent"
                            radius: 4
                        }

                        // The Actual Sub-Menu Popup
                        Menu {
                            id: searchPlaylistSubMenu
                            title: "Add to Playlist"

                            // Popup Window Background
                            background: Rectangle {
                                implicitWidth: 220
                                color: "#282828"
                                border.color: "#121212"
                                radius: 6
                            }

                            Instantiator {
                                model: authBackend.getUserPlaylistNames()
                                delegate: MenuItem {
                                    id: subMenuItem
                                    text: modelData
                                    onTriggered: {
                                        authBackend.addSongToUserPlaylist(modelData, searchMouseArea.songTitle)
                                        searchContextMenu.close()
                                    }

                                    // Inner Item Style
                                    contentItem: Text {
                                        text: subMenuItem.text
                                        color: "white"
                                        font.pixelSize: 14
                                        leftPadding: 12
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        implicitHeight: 40
                                        color: subMenuItem.highlighted ? "#3E3E3E" : "transparent"
                                        radius: 4
                                    }
                                }
                                onObjectAdded: (index, object) => searchPlaylistSubMenu.insertItem(index, object)
                                onObjectRemoved: (index, object) => searchPlaylistSubMenu.removeItem(object)
                            }
                        }
                    }
                }
            }

            // --- ROW VISUALS ---
            RowLayout {
                anchors.fill: resultRow
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 16

                // 1. Icon / Play Button Area
                Item {
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 40

                    // Default Music Icon
                    Image {
                        id: noteIcon
                        source: "assets/icons/music_note.png"
                        anchors.fill: parent
                        visible: !resultRow.isHovered && status === Image.Ready
                        opacity: 0.6
                    }
                    Text {
                        text: "🎵"
                        color: textGrey
                        font.pixelSize: 20
                        anchors.centerIn: parent
                        visible: !resultRow.isHovered && noteIcon.status !== Image.Ready
                    }

                    // Hover Play Button
                    Image {
                        id: playHoverIcon
                        source: "assets/icons/play_filled.png"
                        width: 28; height: 28
                        anchors.centerIn: parent
                        visible: resultRow.isHovered && status === Image.Ready
                    }
                    Text {
                        text: "▶"
                        color: textWhite
                        font.pixelSize: 20
                        anchors.centerIn: parent
                        visible: resultRow.isHovered && playHoverIcon.status !== Image.Ready
                    }
                }

                // 2. Text Info
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: modelData
                        color: resultRow.isHovered ? accentColor : textWhite
                        font.bold: true
                        font.pixelSize: 15
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }
                    Text {
                        text: "Song • Result"
                        color: textGrey
                        font.pixelSize: 12
                    }
                }

                // 4. Quick Add Button
                // 4. Quick Add Button
                                Button {
                                    id: quickAddBtn

                                    // FIX 1: Make it permanently visible to stop the flicker loop
                                    visible: true

                                    background: null
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32

                                    contentItem: Item {
                                        anchors.fill: quickAddBtn

                                        Image {
                                            id: addIcon
                                            source: "assets/icons/add.png"
                                            width: 20; height: 20
                                            anchors.centerIn: parent
                                            visible: status === Image.Ready

                                            // FIX 2: Smart Opacity
                                            // - Hovering Button: 100% (Bright)
                                            // - Hovering Row: 70% (Visible)
                                            // - Idle: 20% (Subtle/faint) -> This keeps it "clean" but usable
                                            opacity: quickAddBtn.hovered ? 1.0 : (resultRow.isHovered ? 0.7 : 0.2)

                                            // Smooth fade for the opacity change
                                            Behavior on opacity { NumberAnimation { duration: 150 } }
                                        }

                                        // Fallback Text
                                        Text {
                                            text: "+"
                                            color: textWhite
                                            font.pixelSize: 24
                                            visible: addIcon.status !== Image.Ready
                                            anchors.centerIn: parent

                                            // Same opacity logic for text fallback
                                            opacity: quickAddBtn.hovered ? 1.0 : (resultRow.isHovered ? 0.7 : 0.2)
                                        }
                                    }

                                    onClicked: searchContextMenu.popup()
                                }
            }
        }
    }
}
