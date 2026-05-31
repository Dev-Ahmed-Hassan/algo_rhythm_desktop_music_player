import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: homeView
    // --- BACKGROUND GRADIENT (Premium Feel) ---
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: "#1a1f2e" } // Dark Blue-Grey at top
            GradientStop { position: 0.4; color: "#0F1115" } // Fades to your base black
            GradientStop { position: 1.0; color: "#0F1115" }
        }

    // --- Modern Palette ---
            readonly property color textWhite: "#FFFFFF"
            readonly property color textGrey: "#B3B3B3"
            readonly property color cardBaseColor: "#1E222B"
            readonly property color cardHoverColor: "#2A2F3B"
            readonly property color accentColor: "#00C2FF"

    // 1. The Models
    property var songsModel: []
    property var playlistModel: []

    // 2. Load Data on Startup
    Component.onCompleted: {
        songsModel = backend.getAllTitles()
        playlistModel = authBackend.getUserPlaylistNames()
    }

    // Auto-refresh when clicking the Home tab
    onVisibleChanged: {
        if (visible) {
            refresh()
        }
    }

    // Listen for Playlist Changes
    Connections {
        target: authBackend
        function onPlaylistsChanged() {
            homeView.playlistModel = authBackend.getUserPlaylistNames()
        }
    }

    function refresh() {
        songsModel = backend.getAllTitles()
        playlistModel = authBackend.getUserPlaylistNames()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 20

        // --- Header Section ---
        RowLayout {
            spacing: 12
            Layout.fillWidth: true

            Image {
                source: "assets/icons/library_music.png"
                sourceSize.width: 28; sourceSize.height: 28
                opacity: 0.9
                Rectangle { width: 28; height: 28; color: "transparent"; border.color: "white"; visible: parent.status !== Image.Ready }
            }

            Text {
                text: "All Loaded Songs"
                color: textWhite
                font.bold: true
                font.pixelSize: 24
                font.family: "Arial"
            }
        }

        // --- Grid View ---
        GridView {
            id: songGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            cellWidth: 170
            cellHeight: 230

            model: songsModel

            delegate: Item {
                width: songGrid.cellWidth
                height: songGrid.cellHeight

                // Container for Hover Logic
                Rectangle {
                    id: cardBackground
                    width: 150
                    height: 210
                    radius: 6
                    border.color: cardMouseArea.containsMouse ? "#444" : "transparent"
                    border.width: 1
                    // Logic: Highlight card if hovering the card OR the options button
                    color: (cardMouseArea.containsMouse || optionsBtn.hovered) ? cardHoverColor : cardBaseColor
                    anchors.centerIn: parent

                    Behavior on color { ColorAnimation { duration: 150 } }

                    // --- LAYER 1: MAIN MOUSE AREA (Background Layer) ---
                    // Defined FIRST so it sits BEHIND the buttons.
                    // This allows the Options Button (defined later) to intercept clicks.
                    MouseArea {
                        id: cardMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor

                        property string songTitle: modelData

                        onClicked: (mouse) => {
                            if (mouse.button === Qt.LeftButton) {
                                backend.playSongWithRadio(songTitle)
                            } else if (mouse.button === Qt.RightButton) {
                                contextMenu.popup()
                            }
                        }

                        // --- CONTEXT MENU ---
                        Menu {
                            id: contextMenu
                            title: "Options"

                            background: Rectangle {
                                implicitWidth: 220
                                color: "#282828"
                                border.color: "#121212"
                                radius: 6
                            }

                            MenuItem {
                                id: playNextItem
                                text: "Play Next"
                                onTriggered: {
                                    backend.playNext(cardMouseArea.songTitle)
                                    if (typeof queueList !== "undefined") queueList.model = backend.getQueueTitles()
                                }
                                contentItem: RowLayout {
                                    spacing: 12
                                    Item {
                                        Layout.preferredWidth: 18; Layout.preferredHeight: 18
                                        Image {
                                            id: iconNext
                                            source: "assets/icons/next.png"
                                            anchors.fill: parent
                                            visible: status === Image.Ready
                                            opacity: 0.9
                                        }
                                        Text { text: "⏭"; color: "white"; font.pixelSize: 14; visible: iconNext.status !== Image.Ready; anchors.centerIn: parent }
                                    }
                                    Text { text: playNextItem.text; color: "white"; font.pixelSize: 14; Layout.fillWidth: true }
                                }
                                background: Rectangle { implicitHeight: 40; color: playNextItem.highlighted ? "#3E3E3E" : "transparent"; radius: 4 }
                            }

                            MenuItem {
                                id: queueItem
                                text: "Add to Queue"
                                onTriggered: {
                                    backend.appendToQueue(cardMouseArea.songTitle)
                                    if (typeof queueList !== "undefined") queueList.model = backend.getQueueTitles()
                                }
                                contentItem: RowLayout {
                                    spacing: 12
                                    Item {
                                        Layout.preferredWidth: 18; Layout.preferredHeight: 18
                                        Image {
                                            id: iconQueue
                                            source: "assets/icons/add-list.png"
                                            anchors.fill: parent
                                            visible: status === Image.Ready
                                            opacity: 0.9
                                        }
                                        Text { text: "≣"; color: "white"; font.pixelSize: 14; visible: iconQueue.status !== Image.Ready; anchors.centerIn: parent }
                                    }
                                    Text { text: queueItem.text; color: "white"; font.pixelSize: 14; Layout.fillWidth: true }
                                }
                                background: Rectangle { implicitHeight: 40; color: queueItem.highlighted ? "#3E3E3E" : "transparent"; radius: 4 }
                            }

                            MenuSeparator {
                                contentItem: Rectangle { implicitWidth: 200; implicitHeight: 1; color: "#404040" }
                                padding: 6
                            }

                            // --- ITEM 3: Add to Playlist ---
                            MenuItem {
                                id: playlistLauncher
                                text: "Add to Playlist"
                                onTriggered: playlistSubMenu.popup(playlistLauncher.width, 0)
                                hoverEnabled: true

                                Timer {
                                    id: hoverTimer
                                    interval: 150
                                    onTriggered: {
                                        if (playlistLauncher.hovered && !playlistSubMenu.visible) {
                                            playlistSubMenu.popup(playlistLauncher.width, 0)
                                        }
                                    }
                                }

                                onHoveredChanged: hovered ? hoverTimer.start() : hoverTimer.stop()

                                contentItem: RowLayout {
                                    spacing: 12
                                    Item {
                                        Layout.preferredWidth: 18; Layout.preferredHeight: 18
                                        Image {
                                            id: iconFolder
                                            source: "assets/icons/add.png"
                                            anchors.fill: parent
                                            visible: status === Image.Ready
                                            opacity: 0.9
                                        }
                                        Text { text: "📂"; color: "white"; font.pixelSize: 14; visible: iconFolder.status !== Image.Ready; anchors.centerIn: parent }
                                    }
                                    Text { text: playlistLauncher.text; color: "white"; font.pixelSize: 14; Layout.fillWidth: true }
                                    Text { text: "›"; color: "#b3b3b3"; font.pixelSize: 18 }
                                }
                                background: Rectangle { implicitHeight: 40; color: playlistLauncher.highlighted ? "#3E3E3E" : "transparent"; radius: 4 }

                                // --- SUBMENU ---
                                Menu {
                                    id: playlistSubMenu
                                    title: "Add to Playlist"

                                    background: Rectangle {
                                        implicitWidth: 220
                                        color: "#282828"
                                        border.color: "#121212"
                                        radius: 6
                                    }

                                    Instantiator {
                                        model: homeView.playlistModel

                                        delegate: MenuItem {
                                            id: subMenuItem
                                            text: modelData
                                            onTriggered: {
                                                authBackend.addSongToUserPlaylist(modelData, cardMouseArea.songTitle)
                                                contextMenu.close()
                                            }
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
                                        onObjectAdded: (index, object) => playlistSubMenu.insertItem(index, object)
                                        onObjectRemoved: (index, object) => playlistSubMenu.removeItem(object)
                                    }
                                }
                            }
                        }
                    }

                    // --- LAYER 2: VISUALS & BUTTONS (Top Layer) ---
                    // Because this is defined AFTER the MouseArea, elements here (like Buttons)
                    // will catch mouse events before the background MouseArea does.
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        // --- Album Art Area ---
                        Rectangle {
                                                    id: albumArtArea
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 126
                                                    radius: 4
                                                    clip: true

                                                    // Placeholder Gradient (Fixes "Empty" look)
                                                    gradient: Gradient {
                                                            orientation: Gradient.Vertical
                                                            GradientStop { position: 0.0; color: "#333" }
                                                            GradientStop { position: 1.0; color: "#111" } // Made bottom slightly darker for depth
                                                        }

                                                    Image {
                                                        source: "assets/icons/spotify.png"
                                                        anchors.fill: parent
                                                        fillMode: Image.PreserveAspectCrop // Better fit
                                                        opacity: 0.8
                                                        visible: status === Image.Ready
                                                    }

                            // --- Play Button Overlay (Bottom Right) ---
                            Rectangle {
                                width: 40
                                height: 40
                                radius: 20
                                color: accentColor
                                anchors.bottom: parent.bottom
                                anchors.right: parent.right
                                anchors.bottomMargin: 4
                                anchors.rightMargin: 4

                                // Show if hovering card OR options button
                                opacity: (cardMouseArea.containsMouse || optionsBtn.hovered) ? 1.0 : 0.0

                                transform: Translate {
                                    y: (cardMouseArea.containsMouse || optionsBtn.hovered) ? 0 : 8
                                    Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutQuad } }
                                }

                                Behavior on opacity { NumberAnimation { duration: 200 } }

                                Image {
                                    source: "assets/icons/play_filled.png"
                                    width: 20; height: 20
                                    anchors.centerIn: parent
                                    visible: status === Image.Ready
                                }
                                Text { text: "▶"; anchors.centerIn: parent; visible: parent.children[0].status !== Image.Ready }
                            }

                            // --- OPTIONS BUTTON (Top Right) ---
                            Button {
                                id: optionsBtn
                                width: 28; height: 28
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 6

                                // Always physically there (for layout), hidden by opacity
                                visible: true

                                // Opacity Logic: Hovering button = 1.0, Hovering card = 0.7, Else = 0
                                opacity: optionsBtn.hovered ? 1.0 : (cardMouseArea.containsMouse ? 0.7 : 0.0)
                                Behavior on opacity { NumberAnimation { duration: 150 } }

                                // No background circle
                                background: null

                                contentItem: Text {
                                    text: "⋮"
                                    color: "white"
                                    font.bold: true
                                    font.pixelSize: 22
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    // Outline for visibility on light images
                                    style: Text.Outline; styleColor: "black"
                                }

                                // This works now because it sits on top of cardMouseArea
                                onClicked: contextMenu.popup()
                            }
                        }

                        // --- Song Title ---
                        Text {
                            text: modelData
                            color: textWhite
                            font.bold: true
                            font.pixelSize: 14
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }
    }
}
