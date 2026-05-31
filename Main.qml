import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs

Window {
    visible: true
    width: 1000; height: 700
    title: "AlgoRythm"
    color: "#121212"

    // ============================
    // 1. LOGIN VIEW
    // ============================
    Rectangle {
        id: loginView
        anchors.fill: parent
        color: "#121212"
        visible: true // Visible by default
        z: 200 // Ensure it covers everything

        Column {
            anchors.centerIn: parent
            spacing: 20

            Text { text: "AlgoRythm Login"; color: "white"; font.pixelSize: 24 }

            TextField { id: usernameInput; placeholderText: "Username"; width: 200 }
            TextField { id: passwordInput; placeholderText: "Password"; echoMode: TextInput.Password; width: 200 }

            Row {
                spacing: 10
                Button {
                    text: "Login"
                    onClicked: {
                        if (authBackend.loginUser(usernameInput.text, passwordInput.text)) {
                            loginView.visible = false
                            mainView.visible = true
                            currentUserDisplay.text = "Logged in as: " + authBackend.getCurrentUser()
                        } else {
                            statusText.text = "Login Failed!"
                        }
                    }
                }
                Button {
                    text: "Sign Up"
                    onClicked: {
                        if (authBackend.registerUser(usernameInput.text, passwordInput.text)) {
                            statusText.text = "Account Created! Please Login."
                        } else {
                            statusText.text = "Username Taken!"
                        }
                    }
                }
            }
            Text { id: statusText; color: "red"; font.pixelSize: 14 }
        }
    }

    // ============================
    // 2. MAIN APP VIEW
    // ============================
    Item {
        id: mainView
        anchors.fill: parent
        visible: false // Hidden by default

        // --- TOP BAR (Floating Elements) ---

        // User Status (Top Left)
        Text {
            id: currentUserDisplay
            text: "Guest"
            color: "gray"
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            font.pixelSize: 14
        }

        // Logout Button (Top Right)
                Button {
                    text: "🚪 Logout"
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: 20
                    z: 100

                    onClicked: {
                        // 1. STOP THE MUSIC (Add this line!)
                        backend.stop()

                        // 2. Clear Session
                        authBackend.logout()
                        passwordInput.text = ""

                        // 3. Reset UI Text
                        songTitle.text = "No Song Loaded"
                        songArtist.text = "Waiting..."
                        currentTimeText.text = "0:00"
                        totalTimeText.text = "0:00"
                        seekSlider.value = 0

                        // 4. Switch Views
                        mainView.visible = false
                        loginView.visible = true
                        statusText.text = "Logged out successfully."
                    }
                }

        // --- CENTRAL CONTENT ---
        Column {
            anchors.centerIn: parent
            spacing: 15
            width: parent.width * 0.85

            // 1. Song Info
            Text {
                id: songTitle
                text: "No Song Loaded"
                color: "white"
                font.pixelSize: 24
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                width: parent.width
            }

            Text {
                id: songArtist
                text: "Waiting..."
                color: "lightgray"
                font.pixelSize: 18
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // 2. Search Bar Row
                        Row {
                            spacing: 10
                            anchors.horizontalCenter: parent.horizontalCenter
                            z: 10

                            TextField {
                                id: searchBox
                                placeholderText: "Type to search..."
                                width: 250
                                background: Rectangle { color: "white"; radius: 5 }

                                onTextChanged: {
                                    // 1. Always log to console (Requirement)
                                    console.log("Searching for keyword:", text)

                                    if (text.length > 0) {
                                        var matches = backend.searchSongs(text)
                                        console.log("Matches:", matches) // See results in console too

                                        searchResults.model = matches
                                        searchResults.visible = true
                                    } else {
                                        searchResults.visible = false
                                    }
                                }
                            }

                            // The SEARCH BUTTON
                            Button {
                                text: "🔍"
                                onClicked: {
                                    console.log("Direct Load Request:", searchBox.text)

                                    // 1. Try to play exactly what is typed
                                    backend.searchAndPlay(searchBox.text)

                                    // 2. Update UI
                                    songTitle.text = backend.getCurrentTitle()
                                    songArtist.text = "Rating: " + backend.getCurrentRating() + " / 5 Stars"

                                    // 3. Clear results to look clean
                                    searchResults.visible = false
                                    searchBox.text = ""
                                }
                            }

                            Button {
                                text: "🖨️ Debug"
                                onClicked: backend.debugLibrary()
                            }
                        }

            // 3. Search Results Dropdown (Overlay)
            Rectangle {
                width: 250
                height: 150
                color: "#404040"
                visible: searchResults.visible && searchResults.count > 0
                radius: 5
                border.color: "gray"
                anchors.horizontalCenter: parent.horizontalCenter
                z: 100 // Float above everything else

                ListView {
                    id: searchResults
                    anchors.fill: parent
                    clip: true
                    model: []

                    delegate: ItemDelegate {
                        width: parent.width
                        text: modelData
                        background: Rectangle { color: parent.down ? "#606060" : "transparent" }
                        contentItem: Text { text: modelData; color: "white"; padding: 10 }
                        onClicked: {
                            backend.searchAndPlay(modelData)
                            songTitle.text = backend.getCurrentTitle()
                            songArtist.text = "Rating: " + backend.getCurrentRating() + " / 5 Stars"
                            searchResults.visible = false
                            searchBox.text = ""
                        }
                    }
                }
            }

            // 4. Rating Row (Restored!)
            Row {
                spacing: 10
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    text: "Rate Current:"
                    color: "white"
                    anchors.verticalCenter: parent.verticalCenter
                }

                Repeater {
                    model: 5
                    Button {
                        text: (index + 1) + "⭐"
                        width: 40
                        onClicked: {
                            var title = backend.getCurrentTitle()
                            authBackend.setUserRating(title, index + 1)
                            songArtist.text = "Rated " + (index + 1) + " (Personal)"
                        }
                    }
                }
            }

            // ==========================================
            // 5. THE PLAYER CONTROLS (Seek Bar)
            // ==========================================
            Column {
                width: parent.width
                spacing: 5

                // The Slider
                Slider {
                    id: seekSlider
                    width: parent.width
                    from: 0
                    to: 100
                    value: 0
                    onMoved: backend.setPosition(value)

                    handle: Rectangle {
                        x: seekSlider.leftPadding + seekSlider.visualPosition * (seekSlider.availableWidth - width)
                        y: seekSlider.topPadding + seekSlider.availableHeight / 2 - height / 2
                        width: 16; height: 16; radius: 8
                        color: "white"; border.color: "#9c27b0"; border.width: 2
                    }
                    background: Rectangle {
                        x: seekSlider.leftPadding
                        y: seekSlider.topPadding + seekSlider.availableHeight / 2 - height / 2
                        width: seekSlider.availableWidth; height: 4; radius: 2
                        color: "#505050"
                        implicitHeight: 4 // Ensure it has height!
                        Rectangle {
                            width: seekSlider.visualPosition * parent.width
                            height: parent.height
                            color: "#9c27b0"
                            radius: 2
                        }
                    }
                }

                // Time Labels
                Row {
                    width: parent.width
                    Text { id: currentTimeText; text: "0:00"; color: "gray" }
                    Item { width: parent.width - (currentTimeText.width + totalTimeText.width); height: 1 }
                    Text { id: totalTimeText; text: "0:00"; color: "gray" }
                }
            }

            // ==========================================
            // 6. MAIN BUTTONS ROW
            // ==========================================
            Row {
                spacing: 15
                anchors.horizontalCenter: parent.horizontalCenter

                Button {
                    text: "➕ Add"
                    onClicked: fileDialog.open()
                }

                Button { text: "⏮️"; onClicked: { backend.prev(); songTitle.text = backend.getCurrentTitle() } }

                Button {
                    text: "⏯️"
                    font.pixelSize: 20
                    onClicked: backend.playPause()
                    background: Rectangle { color: "#9c27b0"; radius: 25 }
                    contentItem: Text { text: parent.text; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    width: 50; height: 50
                }

                Button { text: "⏭️"; onClicked: { backend.next(); songTitle.text = backend.getCurrentTitle() } }
            }

            // ==========================================
            // 7. EXTRA CONTROLS (Volume & Features)
            // ==========================================
            Row {
                spacing: 20
                anchors.horizontalCenter: parent.horizontalCenter

                // Volume
                Row {
                    spacing: 5
                    Text { text: "🔊"; color: "white"; anchors.verticalCenter: parent.verticalCenter }
                    Slider {
                        width: 100
                        from: 0; to: 100; value: 50
                        onMoved: backend.setVolume(value)
                    }
                }

                Button { text: "🧠 Smart Shuffle"; onClicked: { backend.playSmartShuffle(); songTitle.text = backend.getCurrentTitle(); songArtist.text = "Smart Shuffle Mode" } }
                Button { text: "✨ Similar"; onClicked: { recList.model = backend.getRecommendedTitles(); recDrawer.open() } }
                Button { text: "↩️ Undo"; onClicked: { backend.undo(); songTitle.text = backend.getCurrentTitle() } }
                Button { text: "📂 Import"; onClicked: folderDialog.open() }
                Button { text: "💾 Save"; onClicked: { backend.saveData(); songArtist.text = "Saved!" } }
            }

            // 8. Social Area
            Row {
                spacing: 10
                anchors.horizontalCenter: parent.horizontalCenter
                TextField { id: friendNameInput; placeholderText: "Friend's Name"; width: 120 }
                Button { text: "📩 Send"; onClicked: { var status = authBackend.sendSong(friendNameInput.text, backend.getCurrentTitle()); songArtist.text = status } }
                Button { text: "📬 Inbox"; onClicked: { var msgs = authBackend.getInbox(); console.log(msgs); songArtist.text = "Check Console" } }
            }

            // Connect Signals
            Connections {
                target: backend
                function onPositionChanged(pos) {
                    if (!seekSlider.pressed) seekSlider.value = pos
                    var m = Math.floor(pos / 60000); var s = Math.floor((pos % 60000) / 1000)
                    currentTimeText.text = m + ":" + (s < 10 ? "0" : "") + s
                }
                function onDurationChanged(dur) {
                    seekSlider.to = dur
                    var m = Math.floor(dur / 60000); var s = Math.floor((dur % 60000) / 1000)
                    totalTimeText.text = m + ":" + (s < 10 ? "0" : "") + s
                }
            }
        } // End Central Column

        // --- OVERLAYS ---

        // Recommendation Drawer
        Drawer {
            id: recDrawer
            width: parent.width * 0.66
            height: parent.height
            edge: Qt.RightEdge
            background: Rectangle { color: "#2b2b2b"; border.color: "#9c27b0"; border.width: 2 }

            Column {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 15
                Text { text: "✨ Recommended For You"; color: "#9c27b0"; font.pixelSize: 22; font.bold: true }
                Text { text: "Based on: " + (songTitle.text || "History"); color: "lightgray"; font.pixelSize: 14 }

                ListView {
                    id: recList
                    width: parent.width; height: parent.height - 100
                    clip: true
                    model: []
                    delegate: ItemDelegate {
                        width: parent.width
                        text: modelData
                        contentItem: Text { text: modelData; color: "white"; font.pixelSize: 16; padding: 10 }
                        background: Rectangle { color: parent.down ? "#505050" : "#353535"; radius: 5 }
                        onClicked: {
                            var cleanTitle = modelData.split(" (")[0]
                            backend.searchAndPlay(cleanTitle)
                            songTitle.text = backend.getCurrentTitle()
                            recDrawer.close()
                        }
                    }
                }
            }
        }

        // Dialogs
        FileDialog {
            id: fileDialog
            title: "Please choose a song"
            nameFilters: ["Music files (*.mp3 *.wav *.ogg *.m4a)"]
            onAccepted: {
                // Converting to string ensures backend gets a usable path
                backend.addToPlaylist(selectedFile.toString())
                songTitle.text = backend.getCurrentTitle()
                songArtist.text = "Rating: " + backend.getCurrentRating() + " / 5 Stars"
            }
        }

        FolderDialog {
            id: folderDialog
            title: "Select your Music Folder"
            onAccepted: {
                backend.importFolder(selectedFolder.toString())
                songTitle.text = "Library Imported!"
                songArtist.text = "Songs added to Tree."
            }
        }
    }
}
