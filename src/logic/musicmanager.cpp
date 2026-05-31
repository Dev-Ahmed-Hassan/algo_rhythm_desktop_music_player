#include "musicmanager.h"
#include <QDirIterator> // <--- Tool to scan folders


MusicManager::MusicManager(QObject *parent) : QObject(parent)
{
    // 1. CREATE the objects FIRST
    player = new QMediaPlayer(this);
    audioOutput = new QAudioOutput(this);
    player->setAudioOutput(audioOutput);
    audioOutput->setVolume(0.5); // Good default volume

    // 2. CONNECT signals (Now that player exists, this works)
    connect(player, &QMediaPlayer::positionChanged, this, &MusicManager::positionChanged);
    //connect(player, &QMediaPlayer::durationChanged, this, &MusicManager::durationChanged);

    // 3. Initialize variables
    currentSong = nullptr;
    playlistHead = nullptr;
    playlistTail = nullptr;

    // --- AUTO-PLAY ---
    connect(player, &QMediaPlayer::mediaStatusChanged, this, [this](QMediaPlayer::MediaStatus status){
        if (status == QMediaPlayer::EndOfMedia) {
            next(); // Auto-advance when song finishes
        }
    });

    connect(player, &QMediaPlayer::playbackStateChanged, this, [this](QMediaPlayer::PlaybackState state){
        bool isNowPlaying = (state == QMediaPlayer::PlayingState);
        emit playbackStateChanged(isNowPlaying);
    });

    connect(player, &QMediaPlayer::durationChanged, this, &MusicManager::onDurationChanged);

    // 4. Load Data last (so everything is ready to receive data)
    loadData();
}

bool MusicManager::isPlaying()
{
    return player->playbackState() == QMediaPlayer::PlayingState;
}

void MusicManager::playPlaylist(QStringList playlist, QString startingTitle)
{
    if (playlist.isEmpty()) return;

    // 1. CLEAR OLD QUEUE (Memory Management)
    Song* temp = playlistHead;
    while(temp) {
        Song* next = temp->next;
        delete temp;
        temp = next;
    }
    playlistHead = nullptr;
    playlistTail = nullptr;
    currentSong = nullptr;

    // 2. BUILD NEW QUEUE
    for (const QString& title : playlist) {
        // Find details in Library
        Song* libSong = mainLibrary.search(title);
        if (!libSong) continue; // Skip if file deleted/missing

        // Create new Node
        Song* newNode = new Song(libSong->title, libSong->artist, libSong->genre, libSong->filePath, libSong->duration);

        // Link it
        if (!playlistHead) {
            playlistHead = newNode;
            playlistTail = newNode;
        } else {
            playlistTail->next = newNode;
            newNode->prev = playlistTail;
            playlistTail = newNode;
        }

        // 3. SET STARTING POINTER
        // If this node matches the clicked song, set it as current
        if (title == startingTitle) {
            currentSong = newNode;
        }
    }

    // Fallback: If starting song not found (weird error), start at beginning
    if (!currentSong && playlistHead) {
        currentSong = playlistHead;
    }

    // 4. PLAY & NOTIFY
    if (currentSong) {
        player->setSource(QUrl::fromLocalFile(currentSong->filePath));
        player->play();

        // Signal UI to update (Right Sidebar)
        emit queueChanged();
        emit currentSongChanged();

        // Signal UI to update (Player Bar)
        emit durationChanged(player->duration());
    }
}

void MusicManager::debugLibrary()
{
    mainLibrary.printAll();
}

void MusicManager::appendToQueue(QString title)
{
    // 1. Find the song data in the Library
    Song* foundSong = mainLibrary.search(title);

    if (foundSong) {
        // 2. Create a FRESH copy of the node for the Queue
        // (We copy it because the Queue needs its own pointers like 'next' and 'prev')
        Song* queueNode = new Song(foundSong->title, foundSong->artist, foundSong->genre, foundSong->filePath, foundSong->duration);

        // 3. Link it to the existing Queue
        if (playlistTail == nullptr) {
            // Case A: Queue is empty
            playlistHead = queueNode;
            playlistTail = queueNode;
            currentSong = queueNode;

            // If nothing is playing, load this
            player->setSource(QUrl::fromLocalFile(currentSong->filePath));
        }
        else {
            // Case B: Queue has items (Append to end)
            playlistTail->next = queueNode; // Old tail points to new node
            queueNode->prev = playlistTail; // New node points back to old tail
            playlistTail = queueNode;       // New node becomes the tail
        }

        qDebug() << "Queued from Library:" << title;

        // 4. Update the UI
        emit queueChanged();
    }
    else {
        qDebug() << "Could not find song to queue:" << title;
    }
}

QStringList MusicManager::getAllTitles()
{
    QStringList titleList;

    // 1. Get the list of Song pointers from your existing function
    QList<Song*> allSongs = mainLibrary.getAllSongs();

    // 2. Convert each Song pointer to a String (Title) for QML
    for (Song* s : allSongs) {
        if (s) {
            // You can just send the title, or "Title - Artist"
            titleList.append(s->title);
        }
    }

    return titleList;
}

void MusicManager::setPosition(int position)
{
    player->setPosition(position);
}

int MusicManager::getPosition()
{
    return player->position();
}

int MusicManager::getDuration()
{
    return player->duration();
}

void MusicManager::toggleMute() {
    bool newState = !audioOutput->isMuted();
    audioOutput->setMuted(newState);
}

void MusicManager::setVolume(int volume)
{
    audioOutput->setVolume(volume / 100.0); // AudioOutput takes 0.0 to 1.0
}

QStringList MusicManager::getRecommendedTitles()
{
    QStringList titles;

    // Ask the graph based on what is playing NOW
    QList<Song*> recs = smartGraph.getRecommendations(currentSong);

    for (Song* s : recs) {
        // Format: "Title (Genre)"
        titles.append(s->title + " (" + s->genre + ")");
    }

    // If empty (e.g. unique genre), return a fallback message
    if (titles.isEmpty() && currentSong) {
        titles.append("No similar songs found.");
    }

    return titles;
}

void MusicManager::clearDatabase()
{
    // 1. Delete the JSON file from disk
    QString path = getDatabasePath();
    QFile file(path);

    if (file.remove()) {
        qDebug() << "Database file deleted successfully.";
    } else {
        qDebug() << "No database file found to delete (or delete failed).";
    }

    // 2. Clear the RAM structures
    smartGraph.clear();
    // (Note: We can't easily clear 'mainLibrary' without a dedicated function,
    // but clearing the Graph and File ensures the next restart is fresh).

    qDebug() << "RAM Graph cleared. Please RESTART the application to see the empty library.";
}

int MusicManager::getCurrentRating()
{
    if (currentSong) {
        return currentSong->rating;
    }
    return 0; // No song or no rating
}

QString MusicManager::getDatabasePath()
{
    // Saves to your AppData folder (Safe and standard)
    return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation) + "/library.json";
}

void MusicManager::loadData()
{
    smartGraph.clear();
    QString path = getDatabasePath();
    QFile file(path);

    if (!file.exists()) {
        qDebug() << "No database found. Starting fresh.";
        return;
    }

    if (file.open(QIODevice::ReadOnly)) {
        QByteArray data = file.readAll();
        file.close();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray jsonArray = doc.array();

        // Loop through the saved data
        for (const QJsonValue &value : jsonArray) {
            QJsonObject obj = value.toObject();

            QString title = obj["title"].toString();
            QString artist = obj["artist"].toString();
            QString genre = obj["genre"].toString();
            QString path = obj["path"].toString();
            int rating = obj["rating"].toInt();
            int duration = obj["duration"].toInt();

            mainLibrary.addSong(title, artist, genre, path, duration);

            Song* restoredSong = mainLibrary.search(title);
            if (restoredSong) {
                smartGraph.addSong(restoredSong);
                restoredSong->rating = rating;

                // If it had a high rating, put it back in the Heap too!
                if (rating > 0) {
                    smartPlaylist.push(restoredSong);
                }
            }
        }
        qDebug() << "Database loaded successfully!";
    }
}

void MusicManager::saveData()
{
    // 1. Get all songs from the Tree
    QList<Song*> allSongs = mainLibrary.getAllSongs();

    // 2. Create a JSON Array
    QJsonArray jsonArray;

    for (Song* s : allSongs) {
        QJsonObject songObj;
        songObj["title"] = s->title;
        songObj["artist"] = s->artist;
        songObj["genre"] = s->genre;
        songObj["path"] = s->filePath;
        songObj["rating"] = s->rating; // <--- Saving the rating!
        songObj["duration"] = s->duration;

        jsonArray.append(songObj);
    }

    // 3. Wrap in a Document
    QJsonDocument doc(jsonArray);

    // 4. Write to File
    QString path = getDatabasePath();

    // Ensure the folder exists
    QDir dir = QFileInfo(path).absoluteDir();
    if (!dir.exists()) dir.mkpath(".");

    QFile file(path);
    if (file.open(QIODevice::WriteOnly)) {
        file.write(doc.toJson());
        file.close();
        qDebug() << "Database saved to:" << path;
    } else {
        qDebug() << "Failed to save database!";
    }
}

QString MusicManager::cleanTitle(QString rawName)
{
    QString name = rawName;

    // 1. Remove extension
    int lastDot = name.lastIndexOf(".");
    if (lastDot != -1) {
        name = name.left(lastDot);
    }

    // 2. Remove junk
    name.replace("(MP3_160K)", "", Qt::CaseInsensitive);
    name.replace("(Official Audio)", "", Qt::CaseInsensitive);
    name.replace("(Official Music Video)", "", Qt::CaseInsensitive);
    // Add any other junk strings you notice here!

    // 3. Trim spaces
    return name.trimmed();
}

void MusicManager::rateCurrentSong(int rating)
{
    if (currentSong) {
        // 1. Update the Playlist Copy (So UI updates instantly)
        currentSong->rating = rating;

        // 2. Update the Master Library Copy (For Saving)
        // We use the title to find the original node in the Tree
        Song* libraryNode = mainLibrary.search(currentSong->title);

        if (libraryNode) {
            libraryNode->rating = rating;
            qDebug() << "Synced rating to Library Node:" << libraryNode->title;

            // 3. Also update the Heap (Smart Shuffle) with the Library Node
            // This ensures Smart Shuffle uses the permanent node
            smartPlaylist.push(libraryNode);
        } else {
            qDebug() << "Warning: Rated song not found in Library (External file?)";
        }

        qDebug() << "Rated" << currentSong->title << "as" << rating << "stars.";
    }
}

void MusicManager::playSmartShuffle()
{
    if (smartPlaylist.isEmpty()) {
        qDebug() << "Smart Shuffle is empty! Rate some songs first.";
        return;
    }

    // 1. Get the best song (O(1) or O(log n))
    Song* bestSong = smartPlaylist.popMax();

    if (bestSong) {
        // 2. Play it
        // We set it as current so Next/Prev logic still partially works relative to it
        currentSong = bestSong;
        playCurrent();
        qDebug() << "Smart Shuffle playing:" << bestSong->title << "Rating:" << bestSong->rating;
    }
}

QStringList MusicManager::searchSongs(QString keyword)
{
    QStringList titles;

    // 1. Get objects from Tree
    QList<Song*> matches = mainLibrary.findAll(keyword);

    // 2. Convert to StringList
    for (Song* s : matches) {
        titles.append(s->title);
    }

    return titles;
}

void MusicManager::searchAndPlay(QString title)
{
    // 1. Look in the "Server" (BST)
    Song* foundSong = mainLibrary.search(title);

    if (foundSong) {
        // 2. If found, add to "Session" (Playlist)
        // We utilize our existing function!
        addToPlaylist(foundSong->filePath);

        // 3. Update the UI to show we found it
        // (addToPlaylist auto-plays if it's the first song)
    } else {
        qDebug() << "Song not found in Library!";
    }
}

void MusicManager::importFolder(QString path)
{
    // 1. Sanitize
    QUrl url(path);
    if (url.isLocalFile()) {
        path = url.toLocalFile();
    }

    QStringList filters;
    filters << "*.mp3" << "*.wav" << "*.ogg" << "*.m4a" << "*.flac";

    QDirIterator it(path, filters, QDir::Files, QDirIterator::Subdirectories);

    int count = 0; // Track how many we add
    while (it.hasNext()) {
        QString filePath = it.next();
        QString fileName = it.fileName();

        // 1. Remove extension
        int lastDot = fileName.lastIndexOf(".");
        QString nameOnly = (lastDot != -1) ? fileName.left(lastDot) : fileName;

        // 2. Split by " - "
        QStringList parts = nameOnly.split(" - ");

        QString artist = "Unknown Artist";
        QString title = nameOnly;
        QString genre = "Unknown Genre";

        if (parts.size() >= 3) {
            artist = parts[0].trimmed();
            title = parts[1].trimmed();
            genre = parts[2].trimmed();
        }
        else if (parts.size() == 2) {
            artist = parts[0].trimmed();
            title = parts[1].trimmed();
        }

        // 3. Add to Tree
        mainLibrary.addSong(title, artist, genre, filePath, 0);

        // 4. Add to Smart Graph
        Song* justAdded = mainLibrary.search(title);
        if (justAdded) {
            smartGraph.addSong(justAdded);
        }
        count++;
    }

    qDebug() << "Imported" << count << "songs.";

    saveData();

    emit queueChanged();
    emit libraryChanged();
}

void MusicManager::stop() {
    player->stop();
    currentSong = nullptr;
    emit currentSongChanged();
    emit queueChanged();
}



void MusicManager::addToHistory(Song* song) {
    if (song) {
        historyStack.push(song);
    }
}


void MusicManager::clearAllData()
{
    // 1. Stop playback
    if (player) player->stop();
    currentSong = nullptr;

    // 2. Clear Runtime Data Structures
    mainLibrary.clear();     // You might need to add a clear() method to LibraryTree
    historyStack.clear();    // You might need to add a clear() method to CustomStack
    smartGraph.clear();      // You might need to add a clear() method to RecommendationGraph

    // 3. Clear Queue (if you have a queue list variable)
    // queue.clear();
    playlistHead = nullptr;
    playlistTail = nullptr;

    // 4. Delete the JSON Database File
    QFile file(getDatabasePath());
    if (file.exists()) {
        file.remove();
    }

    qDebug() << "MusicManager: All library data wiped.";

    // 5. Notify UI
    emit queueChanged();
    emit libraryChanged();
    emit currentSongChanged();
    emit durationChanged(0);
    emit positionChanged(0);
}


void MusicManager::playCurrent()
{
    if (currentSong) {
        player->setSource(QUrl::fromLocalFile(currentSong->filePath));
        player->play();
        emit currentSongChanged();
    }
}

void MusicManager::addToPlaylist(QString path)
{
    qDebug() << "--- ADD TO PLAYLIST CALLED ---";

    // 1. SANITIZE PATH (CRITICAL FIX)
    // This converts "file:///C:/Songs/music.mp3" -> "C:/Songs/music.mp3"
    QUrl url(path);
    if (url.isLocalFile()) {
        path = url.toLocalFile();
    }
    qDebug() << "Clean Path:" << path;

    // 2. Parse File Info
    QFileInfo fileInfo(path);
    QString nameOnly = fileInfo.baseName();

    // Simple parsing logic (Artist - Title - Genre)
    QStringList parts = nameOnly.split(" - ");
    QString artist = (parts.size() >= 2) ? parts[0].trimmed() : "Unknown Artist";
    QString title = (parts.size() >= 2) ? parts[1].trimmed() : nameOnly;
    QString genre = (parts.size() >= 3) ? parts[2].trimmed() : "Unknown";

    // 3. Create and Add to Library Structures
    Song* newSong = new Song(title, artist, genre, path, 0);
    mainLibrary.addSong(title, artist, genre, path, 0); // Search Tree
    smartGraph.addSong(newSong);                        // Recommendations

    // 4. QUEUE LOGIC
    // If nothing is playing, start this song immediately.
    if (playlistHead == nullptr) {
        playlistHead = newSong;
        playlistTail = newSong;
        currentSong = newSong;

        qDebug() << "Queue was empty. Playing immediately.";
        player->setSource(QUrl::fromLocalFile(path));
        player->play();
    }
    else {
        // If music IS playing, we just add it to the library.
        // Optional: If you want it to appear in "Next Up", uncomment the line below:
        appendToQueue(title);
        qDebug() << "Queue active. Song added to library background.";
    }

    // 5. SAVE AND REFRESH (CRITICAL FIX)
    saveData();          // Saves to users.json/database.json
    emit queueChanged(); // Updates the UI right away
    emit libraryChanged();
    emit currentSongChanged();
}

void MusicManager::playSongWithRadio(QString title)
{
    // 1. SEARCH using LibraryTree
    Song* foundSong = mainLibrary.search(title);

    if (foundSong == nullptr) {
        qDebug() << "Error: Song not found in Library Tree:" << title;
        return;
    }

    if (currentSong) {
        addToHistory(currentSong);
    }

    // 2. CLEAR OLD QUEUE
    playlistHead = nullptr;
    playlistTail = nullptr;
    currentSong = nullptr;

    // 3. START NEW QUEUE
    // Create a fresh node for the queue logic
    Song* firstNode = new Song(foundSong->title, foundSong->artist, foundSong->genre, foundSong->filePath, foundSong->duration);

    playlistHead = firstNode;
    playlistTail = firstNode;
    currentSong = firstNode;

    // 4. PLAY IMMEDIATELY
    player->setSource(QUrl::fromLocalFile(currentSong->filePath));
    player->play();

    // 5. GRAPH MAGIC (Fixed)
    // FIX: Pass the 'foundSong' pointer, not the string title
    QList<Song*> recommendations = smartGraph.getRecommendations(foundSong);

    int limit = 0;
    // Iterate through the list of Song pointers directly
    for (Song* recData : recommendations) {
        if (limit >= 10) break;

        // Don't queue the same song again
        if (recData->title == title) continue;

        // Create new node for the Queue
        Song* radioNode = new Song(recData->title, recData->artist, recData->genre, recData->filePath, recData->duration);

        // Append to Linked List
        playlistTail->next = radioNode;
        radioNode->prev = playlistTail;
        playlistTail = radioNode;

        limit++;
        qDebug() << "Smart Radio Added:" << recData->title;
    }
    emit queueChanged();
    emit currentSongChanged();
}

QStringList MusicManager::getQueueTitles() {
    QStringList list;
    Song* temp = currentSong;

    // Start from the *next* song, or include current? Usually Queue shows "Next Up"
    if (temp) temp = temp->next;

    while (temp != nullptr) {
        list.append(temp->title);
        temp = temp->next;
    }
    return list;
}

QStringList MusicManager::getHistoryTitles() {
    QStringList list;
    CustomStack tempStack;

    // 1. Transfer to temp stack (Reverses order temporarily)
    while (!historyStack.isEmpty()) {
        Song* s = historyStack.pop(); // Now this works!
        if (s) {
            list.append(s->title);
            tempStack.push(s);
        }
    }

    // 2. Restore original stack
    while (!tempStack.isEmpty()) {
        historyStack.push(tempStack.pop()); // This works too!
    }

    return list;
}
void MusicManager::next()
{
    // CASE A: Loop One Song (Mode 2)
    if (loopMode == 2 && currentSong) {
        player->setPosition(0);
        player->play();
        return;
        // We do NOT add to history here because it's the same song
    }

    // CASE B: Standard Next (Linked List)
    if (currentSong && currentSong->next) {
        addToHistory(currentSong); // Save old song to history

        currentSong = currentSong->next; // Move pointer forward

        player->setSource(QUrl::fromLocalFile(currentSong->filePath));
        player->play();
        emit queueChanged();
        emit currentSongChanged();

        // UI updates happen via signals (durationChanged)
    }
    // CASE C: Loop Playlist (Mode 1) - End of Queue
    else if (loopMode == 1 && playlistHead) {
        // We reached the end (next is null), but Loop All is ON.
        if (currentSong) addToHistory(currentSong);

        // Jump back to the start!
        // (The nodes were never deleted, so playlistHead is still valid)
        currentSong = playlistHead;

        player->setSource(QUrl::fromLocalFile(currentSong->filePath));
        player->play();
        emit queueChanged();
        emit currentSongChanged();
    }
    else {
        qDebug() << "End of Playlist reached.";
        player->stop();
    }
}

void MusicManager::playPause()
{
    // If no song is loaded, do nothing
    if (player->source().isEmpty()) return;

    if (player->playbackState() == QMediaPlayer::PlayingState) {
        player->pause();
    } else {
        player->play();
    }
}
void MusicManager::prev()
{
    if (currentSong && currentSong->prev) {
        // PUSH to History
        historyStack.push(currentSong);

        // Move backward
        currentSong = currentSong->prev;
        playCurrent();
    }
}


void MusicManager::undo()
{
    // Our custom isEmpty()
    if (!historyStack.isEmpty()) {

        // Get the last played song
        Song* lastSong = historyStack.top();

        // Remove it from the stack
        historyStack.pop();

        // Set it as active and play
        currentSong = lastSong;
        playCurrent();
    }
}



#include <vector>
#include <algorithm>
#include <random>

void MusicManager::moveSongInQueue(int fromIndex, int toIndex)
{
    if (!currentSong || fromIndex == toIndex || fromIndex < 0 || toIndex < 0) return;

    // 1. Find the node we want to MOVE (Node A)
    // Queue starts at currentSong->next (Index 0)
    Song* nodeToMove = currentSong->next;
    int currentI = 0;
    while (nodeToMove && currentI < fromIndex) {
        nodeToMove = nodeToMove->next;
        currentI++;
    }

    if (!nodeToMove) return; // Invalid fromIndex

    // 2. UNLINK Node A
    if (nodeToMove->prev) nodeToMove->prev->next = nodeToMove->next;
    if (nodeToMove->next) nodeToMove->next->prev = nodeToMove->prev;

    // Fix Tail if we moved the last item
    if (nodeToMove == playlistTail) playlistTail = nodeToMove->prev;


    // 3. Find the TARGET position (Node B)
    // We want to insert 'nodeToMove' *after* the node at 'toIndex - 1'
    // effectively making it the new 'toIndex'.

    Song* targetPrev = currentSong; // Default: Insert right after current song (Index 0)

    // If toIndex is 0, we insert after currentSong.
    // If toIndex is 5, we find the node at index 4 and insert after it.
    if (toIndex > 0) {
        // Find the node currently at (toIndex - 1)
        // (Note: We use a temp iterator, careful not to reuse nodeToMove's pointer)
        Song* temp = currentSong->next;
        int j = 0;
        // Search... but skip the node we just unlinked if we encounter it?
        // Actually, since we unlinked it, it's not in the list anymore! Safe.
        while (temp && j < (toIndex - 1)) {
            temp = temp->next;
            j++;
        }
        if (temp) targetPrev = temp;
    }

    // 4. RELINK Node A after targetPrev
    // Current State: targetPrev -> OldNext
    // New State:     targetPrev -> NodeA -> OldNext

    Song* oldNext = targetPrev->next;

    targetPrev->next = nodeToMove;
    nodeToMove->prev = targetPrev;

    nodeToMove->next = oldNext;
    if (oldNext) {
        oldNext->prev = nodeToMove;
    } else {
        // If oldNext was null, NodeA is the new Tail
        playlistTail = nodeToMove;
    }

    qDebug() << "Reordered Queue: Moved index" << fromIndex << "to" << toIndex;
    emit queueChanged();
}

void MusicManager::shuffleQueue()
{
    // 1. Safety Checks
    if (!currentSong || !currentSong->next) {
        qDebug() << "Not enough songs to shuffle.";
        return;
    }

    // 2. Detach the future queue (everything after currentSong)
    QVector<Song*> nodesToShuffle;
    Song* iterator = currentSong->next;

    while (iterator != nullptr) {
        nodesToShuffle.append(iterator);
        iterator = iterator->next;
    }

    // 3. Shuffle the Vector (Standard Random Shuffle)
    std::random_device rd;
    std::mt19937 g(rd());
    std::shuffle(nodesToShuffle.begin(), nodesToShuffle.end(), g);

    // 4. Rebuild the Linked List Links
    // Link currentSong to the new first upcoming song
    currentSong->next = nodesToShuffle[0];
    nodesToShuffle[0]->prev = currentSong;

    // Link the shuffled nodes to each other
    for (int i = 0; i < nodesToShuffle.size() - 1; ++i) {
        nodesToShuffle[i]->next = nodesToShuffle[i + 1];
        nodesToShuffle[i + 1]->prev = nodesToShuffle[i];
    }

    // 5. Fix the Tail
    nodesToShuffle.last()->next = nullptr;
    playlistTail = nodesToShuffle.last();

    // 6. Refresh UI
    qDebug() << "Queue Shuffled!";
    emit queueChanged();
}
void MusicManager::removeFromQueue(int index)
{
    // 1. Safety check: We can't remove "Next Up" if nothing is playing or list is empty
    if (!currentSong || index < 0) return;

    // 2. Start looking from the song AFTER the current one (Index 0 of Queue)
    Song* target = currentSong->next;
    int currentIndex = 0;

    // 3. Traverse the list to find the song at 'index'
    while (target != nullptr && currentIndex < index) {
        target = target->next;
        currentIndex++;
    }

    // 4. If we found the song (target is not null)
    if (target != nullptr) {
        qDebug() << "Removing from queue:" << target->title;

        // --- UNLINKING LOGIC ---

        // Connect the previous node to the next node
        if (target->prev) {
            target->prev->next = target->next;
        }

        // Connect the next node to the previous node
        if (target->next) {
            target->next->prev = target->prev;
        }

        // Update Tail if we removed the very last song
        if (target == playlistTail) {
            playlistTail = target->prev;
        }

        // 5. Delete the node from memory
        delete target;

        // 6. Refresh UI
        emit queueChanged();
    }
}

void MusicManager::toggleLoop() {
    loopMode = (loopMode + 1) % 3; // Cycles 0 -> 1 -> 2 -> 0
    qDebug() << "Loop Mode:" << loopMode;
}

void MusicManager::openFile(QString path)
{
    qDebug() << "================================================";
    qDebug() << "DEBUG: openFile called with RAW path:" << path;

    // 1. Sanitize Path
    QUrl url(path);
    if (url.isLocalFile()) {
        path = url.toLocalFile();
        qDebug() << "DEBUG: Detected local URL. Sanitized to:" << path;
    } else {
        qDebug() << "DEBUG: Path was not a local URL. Keeping as is.";
    }

    // 2. Check if Empty
    if (path.isEmpty()) {
        qDebug() << "ERROR: Path is EMPTY! Aborting playback.";
        qDebug() << "================================================";
        return;
    }

    // 3. Check if File Actually Exists on Disk
    QFileInfo checkFile(path);
    if (checkFile.exists() && checkFile.isFile()) {
        qDebug() << "DEBUG: SUCCESS - File exists on disk.";
        qDebug() << "DEBUG: Absolute Path:" << checkFile.absoluteFilePath();
        qDebug() << "DEBUG: File Size:" << checkFile.size() << "bytes";
    } else {
        qDebug() << "CRITICAL ERROR: File does NOT exist at this path!";
        qDebug() << "DEBUG: Checked path:" << path;
        qDebug() << "================================================";
        return;
    }

    // 4. Create and Add Song
    Song* newSong = new Song(cleanTitle(path), "Unknown", "Unknown", path, 0);
    mainLibrary.addSong(newSong->title, newSong->artist, newSong->genre, newSong->filePath, 0);
    currentSong = newSong;

    // 5. Play
    qDebug() << "DEBUG: Setting player source...";

    // We explicitly create a URL from the local file to ensure it's formatted correctly for Qt6
    QUrl finalUrl = QUrl::fromLocalFile(path);
    qDebug() << "DEBUG: Final QUrl passed to Player:" << finalUrl.toString();

    player->setSource(finalUrl);
    player->play();

    // 6. Save & Update
    saveData();
    emit durationChanged(player->duration());
    emit positionChanged(0);
    emit queueChanged();

    qDebug() << "DEBUG: Playback started.";
    qDebug() << "================================================";
}


void MusicManager::playNext(QString title)
{
    // 1. Find the song data
    Song* found = mainLibrary.search(title);
    if (!found) return;

    // 2. If nothing is playing, just treat this as starting a new session
    if (!currentSong) {
        playSongWithRadio(title);
        return;
    }

    // 3. WIPE THE FUTURE QUEUE
    // Start deleting from the node *after* the current one
    Song* nodeToDelete = currentSong->next;
    while (nodeToDelete != nullptr) {
        Song* nextNode = nodeToDelete->next;
        delete nodeToDelete; // Free memory
        nodeToDelete = nextNode;
    }

    // 4. ATTACH THE NEW SONG
    // Create a fresh node
    Song* newNode = new Song(found->title, found->artist, found->genre, found->filePath, found->duration);
    emit queueChanged();
    // Link it: Current -> New
    currentSong->next = newNode;
    newNode->prev = currentSong;

    // Update Tail
    playlistTail = newNode;

}

void MusicManager::onDurationChanged(qint64 duration)
{
    if (duration <= 0) return;

    // A. Format "3:45"
    qint64 seconds = duration / 1000;
    qint64 m = seconds / 60;
    qint64 s = seconds % 60;
    QString timeStr = QString("%1:%2").arg(m).arg(s, 2, 10, QChar('0'));

    // B. Save to your Hash Table
    QString currentTitle = getCurrentTitle();
    if (!currentTitle.isEmpty()) {
        m_songDurations.insert(currentTitle, timeStr);
    }

    // C. Pass the signal along to QML
    emit durationChanged(duration);
}



// Keep the getters the same...
QString MusicManager::getCurrentTitle()
{
    if (currentSong) return currentSong->title;
    return "No Song Loaded";
}

QString MusicManager::getCurrentArtist()
{
    if (currentSong) return currentSong->artist;
    return "Select a Song";
}

QString MusicManager::getSongArtist(const QString& title)
{
    // 1. Search your existing library tree
    Song* song = mainLibrary.search(title);

    // 2. If found, return the artist you loaded from JSON
    if (song != nullptr) {
        return song->artist;
    }

    // 3. Fallback
    return "Unknown Artist";
}

QString MusicManager::getSongDuration(const QString& title)
{
    // 1. Search existing library
    Song* song = mainLibrary.search(title);

    if (song != nullptr) {
        // 2. Your duration is likely stored as milliseconds (int) in the Song struct
        //    We just need to format it to "MM:SS" string for the UI.

        qint64 seconds = song->duration / 1000;
        qint64 m = seconds / 60;
        qint64 s = seconds % 60;

        // Format as "3:05"
        return QString("%1:%2").arg(m).arg(s, 2, 10, QChar('0'));
    }

    return "--:--";
}
