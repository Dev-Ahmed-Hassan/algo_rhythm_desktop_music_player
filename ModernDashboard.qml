import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

Rectangle {
    id: dashboardRoot
    color: "#0F1115" // UPDATED: Deep Blue-Black

    property var navHistory: [0]
    property int historyPointer: 0
    property bool isManualNav: false

    // --- NOTIFICATION SYSTEM (TOAST) ---
        property string notificationMsg: "" // The text to show
        property bool isErrorNotification: false // To change color (Red/Blue)

        function showNotification(msg, isError) {
            notificationMsg = msg
            isErrorNotification = isError
            notificationTimer.restart()
        }

        Timer {
            id: notificationTimer
            interval: 3000 // 3 Seconds
            onTriggered: notificationMsg = ""
        }
    Connections {
        target: contentStack
        function onCurrentIndexChanged() {
            if (!isManualNav) {
                if (historyPointer < navHistory.length - 1) {
                    navHistory = navHistory.slice(0, historyPointer + 1)
                }
                navHistory.push(contentStack.currentIndex)
                historyPointer = navHistory.length - 1
            }
        }
    }

    property bool showHistory: false
    signal requestLogout()

    function deletePlaylistLogic(playlistName) {
        authBackend.deletePlaylist(playlistName)
        if (contentStack.currentIndex === 1 && libraryViewPage.currentPlaylist === playlistName) {
            contentStack.currentIndex = 0
        }
    }
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ========================================
        // 1. TOP BAR (Header)
        // ========================================
        Rectangle {
            id: topBar
            Layout.fillWidth: true
            Layout.preferredHeight: 64
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#1a1f2e" } // Dark Blue-Grey at top
                GradientStop { position: 0.7; color: "#0F1115" } // Fades to your base black
                GradientStop { position: 1.0; color: "#0F1115" }
            }
            z: 20

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 20

                // --- NAVIGATION CONTROLS ---
                RowLayout {
                    spacing: 12

                    // HOME BUTTON
                    Button {
                        id: homeBtn
                        text: "HOME"
                        Layout.preferredHeight: 32
                        onClicked: contentStack.currentIndex = 0

                        background: Rectangle {
                            color: homeBtn.hovered ? "#2A2F3B" : "transparent" // UPDATED: Cool Hover
                            radius: 16
                        }
                        contentItem: Text {
                            text: homeBtn.text
                            color: "white"
                            font.bold: true
                            verticalAlignment: Text.AlignVCenter
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }

                    // BACK BUTTON
                    Button {
                        id: backBtn
                        Layout.preferredWidth: 32; Layout.preferredHeight: 32
                        enabled: historyPointer > 0

                        background: Rectangle {
                            color: "#1E222B"; radius: 16 // UPDATED: Panel Color
                            opacity: backBtn.enabled ? 0.7 : 0.3
                        }
                        contentItem: Text {
                            text: "<"; color: "white"; anchors.centerIn: parent
                            opacity: backBtn.enabled ? 1.0 : 0.3
                        }
                        onClicked: {
                            if (historyPointer > 0) {
                                isManualNav = true
                                historyPointer--
                                contentStack.currentIndex = navHistory[historyPointer]
                                isManualNav = false
                            }
                        }
                    }

                    // FORWARD BUTTON
                    Button {
                        id: fwdBtn
                        Layout.preferredWidth: 32; Layout.preferredHeight: 32
                        enabled: historyPointer < navHistory.length - 1

                        background: Rectangle {
                            color: "#1E222B"; radius: 16 // UPDATED
                            opacity: fwdBtn.enabled ? 0.7 : 0.3
                        }
                        contentItem: Text {
                            text: ">"; color: "white"; anchors.centerIn: parent
                            opacity: fwdBtn.enabled ? 1.0 : 0.3
                        }
                        onClicked: {
                            if (historyPointer < navHistory.length - 1) {
                                isManualNav = true
                                historyPointer++
                                contentStack.currentIndex = navHistory[historyPointer]
                                isManualNav = false
                            }
                        }
                    }
                }

                // --- SEARCH BAR ---
                Rectangle {
                    id: searchContainer
                    Layout.fillWidth: true
                    Layout.maximumWidth: 400
                    Layout.preferredHeight: 40
                    radius: 20
                    color: "#2A2F3B" // UPDATED: Lighter Cool Grey

                    border.color: searchField.activeFocus ? "#00C2FF" : "transparent" // UPDATED: Blue Focus
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        // Search Icon (Image with Fallback)
                                            Item {
                                                Layout.preferredWidth: 20
                                                Layout.preferredHeight: 20

                                                Image {
                                                    source: "assets/icons/search.png"
                                                    anchors.fill: parent
                                                    fillMode: Image.PreserveAspectFit
                                                    visible: status === Image.Ready
                                                    opacity: 0.5 // Makes it look "gray" like the text was
                                                }

                                                Text {
                                                    text: "🔍"
                                                    color: "gray"
                                                    anchors.centerIn: parent
                                                    visible: parent.children[0].status !== Image.Ready
                                                }
                                            }

                        TextField {
                            id: searchField
                            placeholderText: "What do you want to play?"
                            color: "white"
                            background: null
                            Layout.fillWidth: true
                            font.pixelSize: 14
                            selectByMouse: true

                            onTextChanged: {
                                if (text.length > 0) {
                                    var results = backend.searchSongs(text)
                                    searchResultsPage.searchModel = results
                                    contentStack.currentIndex = 2
                                } else {
                                    contentStack.currentIndex = 0
                                }
                            }
                        }
                    }
                }

                // --- TOAST NOTIFICATION AREA ---
                                Item {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 40
                                    visible: notificationMsg !== "" // Show only when active

                                    Rectangle {
                                        id: toastBg
                                        anchors.centerIn: parent
                                        width: toastText.implicitWidth + 40
                                        height: 36
                                        radius: 6
                                        color: "#2A2F3B" // Neutral Dark Background
                                        border.color: isErrorNotification ? "#e91429" : "#00C2FF" // Colored Border
                                        border.width: 1
                                        clip: true // Important for the timer bar

                                        // Text Content
                                        Text {
                                            id: toastText
                                            text: notificationMsg
                                            color: "white"
                                            font.bold: true
                                            font.pixelSize: 13
                                            anchors.centerIn: parent
                                        }

                                        // --- TIMER BAR (Progress Indicator) ---
                                        Rectangle {
                                            id: timerBar
                                            height: 3
                                            color: isErrorNotification ? "#e91429" : "#00C2FF" // Matches border color
                                            anchors.bottom: parent.bottom
                                            anchors.left: parent.left

                                            // Width starts full, animates to 0
                                            width: parent.width
                                        }
                                    }

                                    // --- ANIMATION LOGIC ---
                                    // Reset animation whenever a new message appears
                                    onVisibleChanged: {
                                        if (visible) {
                                            timerBar.width = toastBg.width // Reset to full
                                            shrinkAnim.restart()
                                        }
                                    }

                                    // The shrinking animation
                                    NumberAnimation {
                                        id: shrinkAnim
                                        target: timerBar
                                        property: "width"
                                        to: 0
                                        duration: 3000 // 3 Seconds
                                        easing.type: Easing.Linear
                                    }
                                }

                // --- ACCOUNT / SETTINGS ---
                RowLayout {
                    spacing: 16
                    Layout.alignment: Qt.AlignRight

                    // SETTINGS BUTTON
                    Button {
                        id: settingsBtn
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32
                        background: null

                        contentItem: Item {
                                                    anchors.fill: parent

                                                    Image {
                                                        source: "assets/icons/settings.png"
                                                        width: 22; height: 22
                                                        anchors.centerIn: parent
                                                        fillMode: Image.PreserveAspectFit
                                                        visible: status === Image.Ready
                                                        opacity: 0.9
                                                    }

                                                    Text {
                                                        text: "⚙️"
                                                        color: "white"
                                                        font.pixelSize: 22
                                                        anchors.centerIn: parent
                                                        visible: parent.children[0].status !== Image.Ready
                                                    }
                                                }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.NoButton
                        }

                        onClicked: {
                            settingsMenu.popup()
                        }

                        Menu {
                            id: settingsMenu
                            y: settingsBtn.height + 5

                            background: Rectangle {
                                implicitWidth: 180
                                color: "#1E222B" // UPDATED
                                border.color: "#0F1115" // UPDATED
                                radius: 6
                            }

                            MenuItem {
                                id: importFolderItem
                                text: "Import Folder"
                                contentItem: Text { text: importFolderItem.text; color: "white"; leftPadding: 10; font.pixelSize: 14 }
                                background: Rectangle { color: importFolderItem.highlighted ? "#2A2F3B" : "transparent" }
                                onTriggered: folderDialog.open()
                            }
                            MenuItem {
                                id: importSongItem
                                text: "Import Song"
                                contentItem: Text { text: importSongItem.text; color: "white"; leftPadding: 10; font.pixelSize: 14 }
                                background: Rectangle { color: importSongItem.highlighted ? "#2A2F3B" : "transparent" }
                                onTriggered: fileDialog.open()
                            }
                            MenuSeparator {
                                contentItem: Rectangle { implicitHeight: 1; color: "#444" }
                                padding: 4
                            }
                            MenuItem {
                                id: clearDataItem
                                text: "Clear All Data"
                                contentItem: Text { text: clearDataItem.text; color: "white"; leftPadding: 10; font.pixelSize: 14 }
                                background: Rectangle { color: clearDataItem.highlighted ? "#2A2F3B" : "transparent" }
                                onTriggered: clearDataConfirmDialog.open()
                            }
                        }
                    }

                    // PROFILE BUTTON
                    Button {
                        id: profileBtn
                        Layout.preferredWidth: 32; Layout.preferredHeight: 32

                        background: Rectangle {
                            id: profileBg
                            radius: 16
                            color: "#555"
                            border.width: contentStack.currentIndex === 3 ? 2 : 0
                            border.color: "#00C2FF" // UPDATED: Blue border
                        }

                        contentItem: Item {
                            anchors.fill: parent
                            Text {
                                text: authBackend.currentUserName.charAt(0).toUpperCase()
                                color: "white"
                                font.bold: true
                                anchors.centerIn: parent
                            }
                            Rectangle {
                                width: 10; height: 10; radius: 5
                                color: "#e91429"
                                anchors.top: parent.top; anchors.right: parent.right
                                visible: authBackend.unreadCount > 0
                            }
                        }

                        onClicked: {
                            contentStack.currentIndex = 3
                        }
                    }
                }
            }
        }

        // ========================================
        // 2. MIDDLE AREA (SplitView)
        // ========================================
        SplitView {
            id: mainSplit
            Layout.fillWidth: true
            Layout.fillHeight: true
            orientation: Qt.Horizontal

            handle: Rectangle {
                implicitWidth: 4
                color: "#0F1115" // UPDATED
            }

            // --- LEFT PANEL: LIBRARY ---
            Rectangle {
                id: leftPanel
                SplitView.preferredWidth: 250
                SplitView.minimumWidth: 150
                SplitView.maximumWidth: 400
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: "#1a1f2e" } // Dark Blue-Grey at top
                    GradientStop { position: 0.4; color: "#0F1115" } // Fades to your base black
                    GradientStop { position: 1.0; color: "#0F1115" }
                }
                radius: 8

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 16

                    // Header
                    RowLayout {
                        Layout.fillWidth: true
                        Image {
                            source: "assets/icons/library_music.png"
                            Layout.preferredWidth: 24; Layout.preferredHeight: 24
                            opacity: 0.7
                            visible: status === Image.Ready
                        }
                        Text {
                            text: "Your Library"
                            color: "white"; font.bold: true; font.pixelSize: 16
                            Layout.fillWidth: true
                        }
                        // Create Playlist Button
                        Button {
                            id: createPlaylistBtn
                            background: null
                            Layout.preferredWidth: 24
                            contentItem: Text { text: "+"; color: "white"; font.pixelSize: 24; anchors.centerIn: parent }
                            onClicked: newPlaylistDialog.open()
                        }
                    }

                    // Library List
                    ListView {
                        id: libraryList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: authBackend.getUserPlaylistNames()

                        delegate: ItemDelegate {
                            id: playlistDelegate
                            width: libraryList.width
                            text: modelData

                            contentItem: RowLayout {
                                spacing: 12

                                // 1. Icon
                                Rectangle {
                                    Layout.preferredWidth: 48; Layout.preferredHeight: 48; color: "#2A2F3B"; radius: 6
                                    Text { text: "S"; anchors.centerIn: parent; color: "#53d9ff"; font.bold: true }
                                }

                                // 2. Text Info
                                ColumnLayout {
                                    spacing: 2
                                    Text {
                                        text: modelData
                                        color: playlistDelegate.hovered ? "white" : "#b3b3b3"
                                        font.bold: true; font.pixelSize: 14
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                    }
                                    Text { text: "Playlist"; color: "gray"; font.pixelSize: 12 }
                                }

                                // 3. SPACER
                                Item { Layout.fillWidth: true }

                                // 4. MENU BUTTON
                                Button {
                                    id: menuBtn
                                    z: 200
                                    Layout.preferredWidth: 30
                                    Layout.preferredHeight: 30
                                    background: null
                                    opacity: menuBtn.hovered ? 1.0 : (playlistDelegate.hovered ? 0.7 : 0.0)
                                    Behavior on opacity { NumberAnimation { duration: 150 } }

                                    contentItem: Text {
                                        text: "⋮"
                                        color: "white"
                                        font.bold: true
                                        font.pixelSize: 20
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    onClicked: libContextMenu.popup()
                                }
                            }

                            background: Rectangle {
                                color: playlistDelegate.down || playlistDelegate.hovered ? "#2A2F3B" : "transparent" // UPDATED
                                radius: 4
                            }

                            onClicked: {
                                libraryViewPage.currentPlaylist = modelData
                                libraryViewPage.refresh()
                                contentStack.currentIndex = 1
                            }

                            MouseArea {
                                anchors.fill: parent
                                z: 100
                                acceptedButtons: Qt.RightButton
                                propagateComposedEvents: true

                                onClicked: (mouse) => {
                                    if (mouse.button === Qt.RightButton) {
                                        libContextMenu.popup()
                                    }
                                }

                                Menu {
                                    id: libContextMenu
                                    z: 200
                                    width: 150

                                    background: Rectangle {
                                        color: "#1E222B"; border.color: "#0F1115"; radius: 6 // UPDATED
                                        implicitWidth: 150
                                    }

                                    MenuItem {
                                        id: renamePlaylistItem
                                        text: "Rename"
                                        contentItem: Text { text: renamePlaylistItem.text; color: "white"; leftPadding: 10 }
                                        background: Rectangle { color: renamePlaylistItem.highlighted ? "#2A2F3B" : "transparent" }
                                        onTriggered: {
                                            renamePlaylistDialog.currentPlaylist = modelData
                                            renamePlaylistDialog.open()
                                        }
                                    }
                                    MenuItem {
                                        id: deletePlaylistItem
                                        text: "Delete"
                                        contentItem: Text { text: deletePlaylistItem.text; color: "white"; leftPadding: 10 }
                                        background: Rectangle { color: deletePlaylistItem.highlighted ? "#2A2F3B" : "transparent" }
                                        onTriggered: {
                                            dashboardRoot.deletePlaylistLogic(modelData)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // --- CENTER PANEL: STACK ---
            StackLayout {
                id: contentStack
                SplitView.fillWidth: true
                SplitView.minimumWidth: 400
                Layout.fillHeight: true
                currentIndex: 0

                HomeView { id: homeViewPage }
                LibraryView { id: libraryViewPage }
                SearchResultsView { id: searchResultsPage }
                ProfileView {
                    id: profilePage
                    onLogoutClicked: dashboardRoot.requestLogout()
                }
            }

            // --- RIGHT PANEL: QUEUE ---
            Rectangle {
                id: rightPanel
                SplitView.preferredWidth: 280
                SplitView.minimumWidth: 200
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: "#1a1f2e" } // Dark Blue-Grey at top
                    GradientStop { position: 0.4; color: "#0F1115" } // Fades to your base black
                    GradientStop { position: 1.0; color: "#0F1115" }
                }
                radius: 8

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 16

                    Text {
                        text: showHistory ? "Recently Played" : "Queue"
                        color: "white"; font.bold: true; font.pixelSize: 16
                    }

                    StackLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        currentIndex: showHistory ? 1 : 0

                        // QUEUE LIST
                        ListView {
                            id: queueList
                            clip: true
                            model: backend.getQueueTitles()
                            spacing: 4

                            delegate: Rectangle {
                                id: queueDelegate
                                width: queueList.width
                                height: 50
                                color: "transparent"
                                radius: 4

                                // Hover BG
                                Rectangle {
                                    anchors.fill: parent
                                    color: queueDragArea.pressed ? "#15191E" : (queueMouseArea.containsMouse ? "#2A2F3B" : "transparent") // UPDATED
                                    radius: 4
                                }

                                MouseArea {
                                    id: queueMouseArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    spacing: 12

                                    // Drag Handle
                                    Text {
                                        text: "☰"
                                        color: queueDragArea.pressed ? "#00C2FF" : "#555" // UPDATED: Blue Handle
                                        Layout.preferredWidth: 20

                                        MouseArea {
                                            id: queueDragArea
                                            anchors.fill: parent
                                            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                                            onPressed: {
                                                queueList.interactive = false
                                                queueDragGhost.text = modelData
                                                queueDragGhost.visible = true
                                            }
                                            onPositionChanged: (mouse) => {
                                                var pos = mapToItem(dashboardRoot, mouse.x, mouse.y)
                                                queueDragGhost.x = pos.x + 10
                                                queueDragGhost.y = pos.y - 20
                                            }
                                            onReleased: (mouse) => {
                                                queueList.interactive = true
                                                queueDragGhost.visible = false
                                                var listPos = mapToItem(queueList, mouse.x, mouse.y)
                                                var targetIndex = queueList.indexAt(10, listPos.y + queueList.contentY)
                                                if (targetIndex !== -1 && targetIndex !== index) {
                                                    backend.moveSongInQueue(index, targetIndex)
                                                }
                                            }
                                        }
                                    }

                                    // Text Info
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text { text: modelData; color: "white"; font.pixelSize: 13; elide: Text.ElideRight; Layout.fillWidth: true }
                                        Text { text: "Next Up"; color: "gray"; font.pixelSize: 11 }
                                    }

                                    // Remove Button
                                    Button {
                                        id: removeQueueBtn
                                        background: null
                                        contentItem: Text { text: "✕"; color: removeQueueBtn.hovered ? "#e91429" : "#555" }
                                        onClicked: backend.removeFromQueue(index)
                                    }
                                }
                            }
                        }

                        // HISTORY LIST
                        ListView {
                            id: historyList
                            clip: true
                            model: backend.getHistoryTitles()
                            spacing: 4

                            delegate: Rectangle {
                                id: historyDelegate
                                width: historyList.width
                                height: 56
                                color: "transparent"
                                radius: 4

                                // Hover Background
                                Rectangle {
                                    id: historyHoverBg
                                    anchors.fill: historyDelegate
                                    color: "#2A2F3B" // UPDATED
                                    visible: historyMouseArea.containsMouse
                                    radius: 4
                                }

                                MouseArea {
                                    id: historyMouseArea
                                    anchors.fill: historyDelegate
                                    hoverEnabled: true
                                    onClicked: backend.playSongWithRadio(modelData)
                                }

                                RowLayout {
                                    anchors.fill: historyDelegate
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 12

                                    // 1. Icon Container
                                    Rectangle {
                                        id: historyIconRect
                                        Layout.preferredWidth: 40
                                        Layout.preferredHeight: 40
                                        color: "#15191E" // UPDATED
                                        radius: 4

                                        Image {
                                            id: historyIcon
                                            source: "assets/icons/music_note.png"
                                            anchors.fill: historyIconRect
                                            anchors.margins: 8
                                            visible: status === Image.Ready
                                            opacity: 0.6
                                        }

                                        Text {
                                            text: "↺"
                                            color: "gray"
                                            font.pixelSize: 20
                                            anchors.centerIn: historyIconRect
                                            visible: historyIcon.status !== Image.Ready
                                        }
                                    }

                                    // 2. Text Details
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignVCenter
                                        spacing: 2

                                        Text {
                                            text: modelData
                                            color: historyMouseArea.containsMouse ? "#00C2FF" : "#b3b3b3" // UPDATED: Blue highlight
                                            font.pixelSize: 13
                                            font.bold: true
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            text: "Previously Played"
                                            color: "#555"
                                            font.pixelSize: 11
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ========================================
        // 3. BOTTOM BAR (Player Controls)
        // ========================================
        Rectangle {
            id: playerBar
            Layout.fillWidth: true
            Layout.preferredHeight: 90
            color: "#0F1115" // UPDATED
            border.color: "#1E222B" // UPDATED
            border.width: 1

            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16

                // --- LEFT: INFO ---
                RowLayout {
                    Layout.preferredWidth: 250
                    spacing: 14

                    // Album Art
                    Rectangle {
                        Layout.preferredWidth: 56; Layout.preferredHeight: 56; color: "#2A2F3B"; radius: 6
                        Image {
                            source: "assets/icons/spotify.png"
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectFit
                            visible: status === Image.Ready
                        }
                        Text {
                            text: "🎵"
                            color: "gray"
                            font.pixelSize: 24
                            anchors.centerIn: parent
                            visible: parent.children[0].status !== Image.Ready
                        }
                    }

                    ColumnLayout {
                        spacing: 4
                        Text {
                            id: playerTitle
                            text: backend.getCurrentTitle()
                            color: "white"; font.bold: true; font.pixelSize: 14
                            Layout.maximumWidth: 150; elide: Text.ElideRight
                        }
                        Text {
                            id: playerArtist
                            text: backend.getCurrentArtist()
                            color: "#b3b3b3"; font.pixelSize: 12
                        }
                    }

                    // Add to Playlist Button
                    Button {
                        id: addToPlaylistBtn
                        background: null
                        Layout.preferredWidth: 32; Layout.preferredHeight: 32
                        enabled: playerTitle.text !== "No Song Loaded"

                        contentItem: Item {
                            anchors.fill: parent
                            Image {
                                source: "assets/icons/add-list.png"
                                width: 24; height: 24
                                anchors.centerIn: parent
                                visible: status === Image.Ready
                                opacity: !addToPlaylistBtn.enabled ? 0.3 : (addToPlaylistBtn.down ? 0.5 : 0.8)
                            }
                            Text {
                                text: "+"
                                color: !addToPlaylistBtn.enabled ? "#444" : (addToPlaylistBtn.down ? "gray" : "white")
                                font.pixelSize: 24
                                anchors.centerIn: parent
                                visible: parent.children[0].status !== Image.Ready
                            }
                        }

                        onClicked: {
                            var h = playerPlaylistMenu.implicitHeight
                            if (h === 0) h = 200 // Fallback
                            playerPlaylistMenu.width = 220
                            playerPlaylistMenu.z = 100
                            playerPlaylistMenu.popup(0, -h - 10)
                        }

                        Menu {
                            id: playerPlaylistMenu
                            width: 220
                            z: 100

                            background: Rectangle {
                                color: "#1E222B" // UPDATED
                                border.color: "#0F1115" // UPDATED
                                radius: 6
                                implicitWidth: 220
                            }

                            MenuItem {
                                id: createFromPlayerItem
                                text: "Create New Playlist"
                                contentItem: Text { text: createFromPlayerItem.text; color: "white"; leftPadding: 10; font.bold: true; verticalAlignment: Text.AlignVCenter }
                                background: Rectangle { color: createFromPlayerItem.highlighted ? "#2A2F3B" : "transparent" }
                                onTriggered: {
                                    newPlaylistDialog.pendingSong = backend.getCurrentTitle()
                                    newPlaylistDialog.open()
                                }
                            }
                            MenuSeparator { contentItem: Rectangle { implicitHeight: 1; color: "#444" } padding: 4 }

                            Instantiator {
                                model: libraryList.model
                                delegate: MenuItem {
                                    id: playerPlaylistItem
                                    text: modelData
                                    contentItem: Text { text: playerPlaylistItem.text; color: "white"; leftPadding: 10; verticalAlignment: Text.AlignVCenter }
                                    background: Rectangle { color: playerPlaylistItem.highlighted ? "#2A2F3B" : "transparent" }
                                    onTriggered: authBackend.addSongToUserPlaylist(modelData, backend.getCurrentTitle())
                                }
                                onObjectAdded: (index, object) => playerPlaylistMenu.insertItem(index + 2, object)
                                onObjectRemoved: (index, object) => playerPlaylistMenu.removeItem(object)
                            }
                        }
                    }
                }

                // --- CENTER: CONTROLS ---
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    // Buttons Row
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 24

                        // 1. Shuffle
                        Button {
                            id: shuffleBtn
                            background: null
                            Layout.preferredWidth: 32; Layout.preferredHeight: 32

                            contentItem: Item {
                                anchors.fill: parent
                                Image {
                                    source: "assets/icons/shuffle.png"
                                    width: 18; height: 18
                                    anchors.centerIn: parent
                                    opacity: shuffleBtn.down ? 0.5 : 0.7
                                    visible: status === Image.Ready
                                }
                                Text {
                                    text: "🔀"
                                    color: shuffleBtn.down ? "gray" : "white"
                                    anchors.centerIn: parent
                                    visible: parent.children[0].status !== Image.Ready
                                }
                            }
                            onClicked: backend.shuffleQueue()
                        }

                        // 2. Previous
                        Button {
                            id: prevBtn
                            background: null
                            Layout.preferredWidth: 32; Layout.preferredHeight: 32

                            contentItem: Item {
                                anchors.fill: parent
                                Image {
                                    source: "assets/icons/previous.png"
                                    width: 24; height: 24
                                    anchors.centerIn: parent
                                    visible: status === Image.Ready
                                    opacity: prevBtn.hovered ? 1.0 : 0.7
                                }
                                Text {
                                    text: "⏮"
                                    color: "white"
                                    font.pixelSize: 22
                                    anchors.centerIn: parent
                                    visible: parent.children[0].status !== Image.Ready
                                }
                            }
                            onClicked: backend.prev()
                        }

                        // 3. Play/Pause
                        Button {
                            id: playPauseBtn
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 36

                            background: Rectangle {
                                width: 36; height: 36; radius: 18
                                color: "#00C2FF" // UPDATED: Blue Button
                                scale: playPauseBtn.down ? 0.9 : 1.0
                                Behavior on scale { NumberAnimation { duration: 100 } }
                            }

                            contentItem: Item {
                                anchors.fill: parent
                                Image {
                                    id: playPauseIcon
                                    source: backend.isPlaying() ? "assets/icons/pause.png" : "assets/icons/play_filled.png"
                                    width: 20; height: 20
                                    anchors.centerIn: parent
                                    visible: status === Image.Ready
                                    fillMode: Image.PreserveAspectFit
                                }
                                Text {
                                    text: backend.isPlaying() ? "⏸" : "▶"
                                    color: "white" // Changed to white for better contrast on blue
                                    font.pixelSize: 16
                                    font.bold: true
                                    anchors.centerIn: parent
                                    visible: playPauseIcon.status !== Image.Ready
                                }
                            }
                            onClicked: backend.playPause()
                        }

                        // 4. Next
                        Button {
                            id: nextBtn
                            background: null
                            Layout.preferredWidth: 32; Layout.preferredHeight: 32

                            contentItem: Item {
                                anchors.fill: parent
                                Image {
                                    source: "assets/icons/next.png"
                                    width: 24; height: 24
                                    anchors.centerIn: parent
                                    visible: status === Image.Ready
                                    opacity: nextBtn.hovered ? 1.0 : 0.7
                                }
                                Text {
                                    text: "⏭"
                                    color: "white"
                                    font.pixelSize: 22
                                    anchors.centerIn: parent
                                    visible: parent.children[0].status !== Image.Ready
                                }
                            }
                            onClicked: backend.next()
                        }

                        // 5. Loop
                                                Button {
                                                    id: loopBtn
                                                    background: null
                                                    Layout.preferredWidth: 32; Layout.preferredHeight: 32

                                                    property int loopState: 0
                                                    Component.onCompleted: loopBtn.loopState = backend.getLoopState()

                                                    contentItem: Item {
                                                        anchors.fill: parent

                                                        // ICON LOGIC
                                                        Image {
                                                            // 0 = Off, 1 = All, 2 = One
                                                            source: loopBtn.loopState === 2 ? "assets/icons/repeat_one.png" :
                                                                   (loopBtn.loopState === 1 ? "assets/icons/repeat.png" : "assets/icons/repeat_zero.png")

                                                            width: 18; height: 18
                                                            anchors.centerIn: parent
                                                            visible: status === Image.Ready

                                                            // Dim the icon if Loop is OFF (State 0), Bright if ON
                                                            opacity: loopBtn.loopState > 0 ? 1.0 : 0.5
                                                        }

                                                        // FALLBACK TEXT
                                                        Text {
                                                            text: loopBtn.loopState === 2 ? "🔂" : "🔁"
                                                            color: loopBtn.loopState > 0 ? "#00C2FF" : "gray" // Blue if active
                                                            font.pixelSize: 18
                                                            anchors.centerIn: parent
                                                            visible: parent.children[0].status !== Image.Ready
                                                        }
                                                    }

                                                    onClicked: {
                                                        backend.toggleLoop()
                                                        loopBtn.loopState = (loopBtn.loopState + 1) % 3

                                                        // Optional: Notification Update
                                                        var msg = ""
                                                        if (loopBtn.loopState === 1) msg = "Loop All"
                                                        else if (loopBtn.loopState === 2) msg = "Loop One"
                                                        else msg = "Loop Off"
                                                        showNotification(msg, false)
                                                    }
                                                }
                    }

                    // Seek Bar
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 400
                        spacing: 8
                        Text { id: currentTimeText; text: "0:00"; color: "#b3b3b3"; font.pixelSize: 11 }

                        Slider {
                            id: seekSlider
                            Layout.fillWidth: true
                            from: 0; to: 100; value: 0
                            onMoved: backend.setPosition(value)

                            background: Rectangle {
                                x: seekSlider.leftPadding
                                y: seekSlider.topPadding + seekSlider.availableHeight / 2 - height / 2
                                implicitHeight: 4; width: seekSlider.availableWidth
                                radius: 2; color: "#555"
                                Rectangle {
                                    width: seekSlider.visualPosition * parent.width
                                    height: parent.height; color: "white"; radius: 2
                                }
                            }
                            handle: Rectangle {
                                x: seekSlider.leftPadding + seekSlider.visualPosition * (seekSlider.availableWidth - width)
                                y: seekSlider.topPadding + seekSlider.availableHeight / 2 - height / 2
                                width: 12; height: 12; radius: 6; color: "white"
                                visible: seekSlider.hovered || seekSlider.pressed
                            }
                        }

                        Text { id: totalTimeText; text: "0:00"; color: "#b3b3b3"; font.pixelSize: 11 }
                    }
                }

                // --- RIGHT: EXTRAS ---
                RowLayout {
                    Layout.preferredWidth: 250
                    Layout.alignment: Qt.AlignRight
                    spacing: 12
                    // Send Song Button
                                        Button {
                                            id: sendSongBtn
                                            background: null
                                            Layout.preferredWidth: 32

                                            // 1. LOGIC: Disable if no song is loaded
                                            // (Checks the 'playerTitle' text element defined earlier in the bar)
                                            enabled: playerTitle.text !== "No Song Loaded"

                                            contentItem: Text {
                                                text: "➤"
                                                // 2. VISUAL: Dim color (#444) if disabled, White if hovered, Gray if idle
                                                color: !sendSongBtn.enabled ? "#444" : (sendSongBtn.hovered ? "white" : "gray")
                                                font.pixelSize: 18
                                                anchors.centerIn: parent
                                            }

                                            onClicked: sendSongDialog.open()

                                            ToolTip.visible: hovered
                                            ToolTip.text: "Send Song"
                                        }

                    // Queue Toggle
                    Button {
                        id: queueToggleBtn
                        background: null
                        Layout.preferredWidth: 32

                        contentItem: Item {
                            anchors.fill: parent
                            Image {
                                source: "assets/icons/queue.png"
                                width: 20; height: 20
                                anchors.centerIn: parent
                                visible: status === Image.Ready
                                opacity: showHistory ? 1.0 : 0.6
                            }
                            Text {
                                text: "≣";
                                color: showHistory ? "#00C2FF" : "gray"; // UPDATED
                                font.pixelSize: 20;
                                anchors.centerIn: parent
                                visible: parent.children[0].status !== Image.Ready
                            }
                        }
                        onClicked: {
                            showHistory = !showHistory
                            if (showHistory) historyList.model = backend.getHistoryTitles()
                            else queueList.model = backend.getQueueTitles()
                        }
                    }

                    // Mute
                    // Mute Button
                    // Mute Button
                                        Button {
                                            id: muteBtn
                                            background: null
                                            Layout.preferredWidth: 32

                                            property bool isMuted: false
                                            property int lastVolume: 50 // Store previous volume to restore it later

                                            contentItem: Item {
                                                anchors.fill: parent

                                                // 1. ICON IMAGE
                                                Image {
                                                    id: muteIcon
                                                    source: muteBtn.isMuted ? "assets/icons/volume-mute.png" : "assets/icons/volume-up.png"
                                                    width: 20; height: 20
                                                    anchors.centerIn: parent
                                                    fillMode: Image.PreserveAspectFit
                                                    visible: status === Image.Ready
                                                    opacity: 0.9
                                                }

                                                // 2. FALLBACK TEXT
                                                Text {
                                                    text: muteBtn.isMuted ? "🔇" : "🔊"
                                                    color: muteBtn.isMuted ? "#e91429" : "gray"
                                                    font.pixelSize: 18
                                                    anchors.centerIn: parent
                                                    visible: muteIcon.status !== Image.Ready
                                                }
                                            }

                                            onClicked: {
                                                if (!isMuted) {
                                                    // MUTE ACTION: Save current volume, then set to 0
                                                    lastVolume = volSlider.value
                                                    volSlider.value = 0
                                                    backend.setVolume(0)
                                                    isMuted = true
                                                } else {
                                                    // UNMUTE ACTION: Restore previous volume
                                                    // If saved volume was 0 (weird edge case), default to 30
                                                    var targetVol = (lastVolume > 0) ? lastVolume : 30
                                                    volSlider.value = targetVol
                                                    backend.setVolume(targetVol)
                                                    isMuted = false
                                                }
                                            }
                                        }

                    // Volume
                                        Slider {
                                                                id: volSlider
                                                                Layout.preferredWidth: 80
                                                                from: 0; to: 100; value: 50

                                                                onMoved: {
                                                                    // 1. Update Backend
                                                                    backend.setVolume(value)

                                                                    // 2. Update Mute Icon Logic
                                                                    // If volume is 0, mute is TRUE. If volume > 0, mute is FALSE.
                                                                    muteBtn.isMuted = (value === 0)
                                                                }

                                                                background: Rectangle {
                                                                    x: volSlider.leftPadding
                                                                    y: volSlider.topPadding + volSlider.availableHeight / 2 - height / 2
                                                                    implicitHeight: 4; width: volSlider.availableWidth
                                                                    radius: 2; color: "#555"
                                                                    Rectangle {
                                                                        width: volSlider.visualPosition * parent.width
                                                                        height: parent.height; color: "white"; radius: 2
                                                                    }
                                                                }
                                                                handle: Rectangle {
                                                                    x: volSlider.leftPadding + volSlider.visualPosition * (volSlider.availableWidth - width)
                                                                    y: volSlider.topPadding + volSlider.availableHeight / 2 - height / 2
                                                                    width: 10; height: 10; radius: 5; color: "white"
                                                                    visible: volSlider.hovered || volSlider.pressed
                                                                }
                                                            }
                }
            }
        }
    }

    // ========================================
    // DIALOGS & GHOSTS
    // ========================================

    FolderDialog {
        id: folderDialog
        title: "Select your Music Folder"
        onAccepted: {
            backend.importFolder(selectedFolder.toString())
            homeViewPage.refresh()
            libraryViewPage.refresh()
        }
    }

    FileDialog {
        id: fileDialog
        title: "Select a Song"
        nameFilters: ["Music files (*.mp3 *.wav *.ogg *.m4a)"]
        onAccepted: {
            backend.addToPlaylist(selectedFile.toString())
            playerTitle.text = backend.getCurrentTitle()
            playerArtist.text = backend.getCurrentArtist()
            homeViewPage.refresh()
            libraryViewPage.refresh()
        }
    }

    Dialog {
            id: newPlaylistDialog
            title: "Create New Playlist"
            anchors.centerIn: parent
            modal: true; focus: true
            standardButtons: Dialog.Ok | Dialog.Cancel
            property string pendingSong: ""
            background: Rectangle { color: "#1E222B"; border.color: "#333"; border.width: 1; radius: 8 }
            onOpened: { newPlaylistName.text = ""; newPlaylistName.forceActiveFocus() }
            onRejected: pendingSong = ""
            ColumnLayout {
                spacing: 15; anchors.fill: parent
                Text { text: "Enter Playlist Name:"; color: "white"; font.bold: true; font.pixelSize: 16; Layout.alignment: Qt.AlignHCenter }
                TextField {
                    id: newPlaylistName
                    placeholderText: "Playlist name"
                    selectByMouse: true; color: "white"; font.pixelSize: 14; Layout.fillWidth: true; Layout.preferredWidth: 250
                    background: Rectangle { color: "#2A2F3B"; radius: 4; border.width: 1; border.color: newPlaylistName.activeFocus ? "#00C2FF" : "transparent" }
                }
            }
            onAccepted: {
                if (newPlaylistName.text !== "") {
                    authBackend.createPlaylist(newPlaylistName.text.trim())
                    if (pendingSong !== "") {
                        authBackend.addSongToUserPlaylist(newPlaylistName.text, pendingSong)
                        pendingSong = ""
                    }
                    showNotification("Playlist Created: " + newPlaylistName.text, false)
                }
            }
        }

    Dialog {
            id: sendSongDialog
            title: "Send to Friend"
            anchors.centerIn: parent
            modal: true
            focus: true
            standardButtons: Dialog.Ok | Dialog.Cancel

            background: Rectangle {
                color: "#1E222B"
                border.color: "#333"
                border.width: 1
                radius: 8
            }

            onOpened: {
                // 1. Reset Input
                receiverNameField.text = ""
                receiverNameField.forceActiveFocus()

                // 2. FORCE REFRESH the song title text when dialog opens
                // (Targeting the ID we added below)
                songTextLabel.text = "Send: " + backend.getCurrentTitle()
            }

            onClosed: { receiverNameField.text = "" }

            ColumnLayout {
                spacing: 15
                anchors.fill: parent

                Text {
                    id: songTextLabel // Added ID here so onOpened can find it
                    text: "Send: " + backend.getCurrentTitle()
                    color: "white"
                    font.bold: true
                    font.pixelSize: 16
                    Layout.alignment: Qt.AlignHCenter
                    elide: Text.ElideRight
                    Layout.maximumWidth: 250
                }

                TextField {
                    id: receiverNameField
                    placeholderText: "Enter Friend's Username"
                    selectByMouse: true
                    color: "white"
                    font.pixelSize: 14
                    Layout.fillWidth: true
                    Layout.preferredWidth: 250
                    background: Rectangle {
                        color: "#2A2F3B"
                        radius: 4
                        border.width: 1
                        border.color: receiverNameField.activeFocus ? "#00C2FF" : "transparent"
                    }
                }
            }

            onAccepted: {
                var result = authBackend.sendSong(receiverNameField.text.trim(), backend.getCurrentTitle())

                if (!result.includes("Sent")) {
                    // FAILURE Case
                    showNotification(result, true) // Show the error message in Red
                    sendSongDialog.open() // Re-open to let user try again
                } else {
                    // SUCCESS Case
                    showNotification("Song Sent Successfully!", false) // Show success in Blue
                }
            }
        }



    Dialog {
            id: renamePlaylistDialog
            title: "Rename Playlist"
            anchors.centerIn: parent
            modal: true; focus: true
            standardButtons: Dialog.Ok | Dialog.Cancel
            property string currentPlaylist: ""
            background: Rectangle { color: "#1E222B"; border.color: "#333"; border.width: 1; radius: 8 }
            onOpened: { renameField.text = currentPlaylist; renameField.forceActiveFocus() }
            ColumnLayout {
                spacing: 15; anchors.fill: parent
                Text { text: "Rename: " + renamePlaylistDialog.currentPlaylist; color: "white"; font.bold: true; font.pixelSize: 16; Layout.alignment: Qt.AlignHCenter; elide: Text.ElideRight; Layout.maximumWidth: 250 }
                TextField {
                    id: renameField
                    placeholderText: "New Name"
                    selectByMouse: true; text: renamePlaylistDialog.currentPlaylist; color: "white"; font.pixelSize: 14; Layout.fillWidth: true; Layout.preferredWidth: 250
                    background: Rectangle { color: "#2A2F3B"; radius: 4; border.width: 1; border.color: renameField.activeFocus ? "#00C2FF" : "transparent" }
                }
            }
            onAccepted: {
                var oldName = renamePlaylistDialog.currentPlaylist
                var newName = renameField.text
                if (newName !== "" && newName !== oldName) {
                    var success = authBackend.renamePlaylist(oldName, newName.trim())
                    if (success) {
                        showNotification("Playlist Renamed", false)
                        if (libraryViewPage.currentPlaylist === oldName) {
                            libraryViewPage.currentPlaylist = newName
                            if (contentStack.currentIndex === 1) libraryViewPage.refresh()
                        }
                    } else {
                        showNotification("Rename Failed", true)
                    }
                }
            }
        }

    // Visual Drag Ghost
    Rectangle {
        id: queueDragGhost
        visible: false
        width: 200; height: 40
        color: "#1E222B" // UPDATED
        border.color: "#00C2FF"; border.width: 1 // UPDATED
        radius: 4
        opacity: 0.9
        z: 100
        property string text: ""

        Text {
            text: parent.text
            color: "white"
            font.bold: true
            anchors.centerIn: parent
        }
    }

    // --- CLEAR DATA CONFIRMATION DIALOG ---
    Dialog {
            id: clearDataConfirmDialog
            title: "Clear All Data?"
            anchors.centerIn: parent
            modal: true
            focus: true

            // 1. Modern Dark Background (Red Border for Danger)
            background: Rectangle {
                color: "#1E222B" // Cool Dark Grey
                border.color: "#e91429" // Red Warning Border
                border.width: 1
                radius: 8
            }

            ColumnLayout {
                spacing: 20
                anchors.fill: parent
                width: 300

                // Warning Message
                Text {
                    text: "Are you sure you want to delete all songs, playlists, and history?\n\nThis action cannot be undone."
                    color: "white"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                }

                // Buttons Row
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 15

                    // Cancel Button
                    Button {
                        id: clearCancelBtn
                        text: "Cancel"
                        Layout.preferredWidth: 100
                        Layout.preferredHeight: 36

                        background: Rectangle {
                            color: "transparent"
                            border.color: "#555"
                            border.width: 1
                            radius: 18
                            opacity: clearCancelBtn.down ? 0.7 : 1.0
                        }
                        contentItem: Text {
                            text: clearCancelBtn.text
                            color: "white"
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: clearDataConfirmDialog.close()
                    }

                    // Delete Button (Destructive)
                    Button {
                        id: clearConfirmBtn
                        text: "Yes, Delete All"
                        Layout.preferredWidth: 120
                        Layout.preferredHeight: 36

                        background: Rectangle {
                            color: "#e91429" // Danger Red
                            radius: 18
                            opacity: clearConfirmBtn.down ? 0.8 : 1.0
                        }
                        contentItem: Text {
                            text: clearConfirmBtn.text
                            color: "white"
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        // --- CORRECTED LOGIC ---
                        onClicked: {
                            // 1. Call Backends
                            backend.clearAllData()
                            authBackend.clearAllData()

                            // 2. Refresh UI
                            homeViewPage.refresh()
                            libraryViewPage.refresh()
                            queueList.model = []
                            historyList.model = []

                            // 3. Reset View
                            contentStack.currentIndex = 0

                            // 4. Show Toast Notification
                            showNotification("All Data Cleared", false)

                            // 5. Close Dialog and return to login
                            clearDataConfirmDialog.close()
                            dashboardRoot.requestLogout()
                        }
                    }
                }
            }
        }

    // ========================================
    // BACKEND CONNECTIONS
    // ========================================
    Connections {
        target: backend
        function onPositionChanged(pos) {
            if (!seekSlider.pressed) seekSlider.value = pos
            var m = Math.floor(pos / 60000)
            var s = Math.floor((pos % 60000) / 1000)
            currentTimeText.text = m + ":" + (s < 10 ? "0" : "") + s
        }
        function onDurationChanged(dur) {
            seekSlider.to = dur
            var m = Math.floor(dur / 60000)
            var s = Math.floor((dur % 60000) / 1000)
            totalTimeText.text = m + ":" + (s < 10 ? "0" : "") + s
            playerTitle.text = backend.getCurrentTitle()
            playerArtist.text = backend.getCurrentArtist()
            queueList.model = backend.getQueueTitles()
            historyList.model = backend.getHistoryTitles()
        }
        function onQueueChanged() {
            queueList.model = backend.getQueueTitles()
        }
        function onLibraryChanged() {
            homeViewPage.refresh()
            libraryViewPage.refresh()
        }
        function onCurrentSongChanged() {
            playerTitle.text = backend.getCurrentTitle()
            playerArtist.text = backend.getCurrentArtist()
            historyList.model = backend.getHistoryTitles()
        }
        function onPlaybackStateChanged(isPlaying) {
                    // This forces QML to re-evaluate the 'source' binding on the button
                    playPauseIcon.source = isPlaying ? "assets/icons/pause.png" : "assets/icons/play_filled.png"
                }
    }

    Connections {
        target: authBackend
        function onPlaylistsChanged() {
            libraryList.model = authBackend.getUserPlaylistNames()
        }

    }
}
