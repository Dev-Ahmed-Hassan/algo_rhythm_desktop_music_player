#include "usermanager.h"
#include <QDebug>
#include <QDir>

UserManager::UserManager(QObject *parent) : QObject(parent)
{
    currentUser = nullptr;
    loadUsers(); // Load accounts on startup
}
void UserManager::logout()
{
    currentUser = nullptr;
    qDebug() << "User logged out.";
    emit currentUserChanged();
    emit unreadCountChanged();
}

void UserManager::clearAllData()
{
    // 1. Logout
    currentUser = nullptr;

    // 2. Wipe Memory (Use the correct variable name 'userDatabase')
    userDatabase.clear();

    // 3. Construct the Robust Path
    QString dataFolder = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QString filePath = QDir(dataFolder).filePath("users.json");
    QDir().mkpath(dataFolder);

    // 4. Wipe File
    QFile file(filePath);
    if (file.open(QIODevice::WriteOnly)) {
        file.write("[]");
        file.close();
        qDebug() << "Wiped user data at:" << filePath;
    } else {
        qDebug() << "Could not open file for wiping (or file didn't exist):" << filePath;
    }

    emit playlistsChanged();
    emit currentUserChanged();
    emit unreadCountChanged();
}


// --- PLAYLIST LOGIC ---

void UserManager::createPlaylist(QString name)
{
    if (!currentUser) return;

    // Check if it already exists
    for (const Playlist &p : currentUser->playlists) {
        if (p.name == name) return; // Duplicate name
    }

    Playlist newP;
    newP.name = name;
    currentUser->playlists.append(newP);
    saveUsers();
    qDebug() << "Created playlist:" << name;
    emit playlistsChanged();
}

void UserManager::addSongToUserPlaylist(QString playlistName, QString songTitle)
{
    if (!currentUser) return;

    // Find the playlist and add the song
    // Note: We use a reference (&) so we modify the actual playlist, not a copy
    for (Playlist &p : currentUser->playlists) {
        if (p.name == playlistName) {
            if (!p.songs.contains(songTitle)) {
                p.songs.append(songTitle);
                saveUsers();
                qDebug() << "Added" << songTitle << "to" << playlistName;
                emit playlistsChanged();
            }
            return;
        }
    }
}

bool UserManager::deletePlaylist(QString playlistName)
{
    if (!currentUser) return false;

    // 1. Find the index of the playlist with this name
    for (int i = 0; i < currentUser->playlists.size(); ++i) {
        if (currentUser->playlists[i].name == playlistName) {

            // 2. Remove at that index
            currentUser->playlists.removeAt(i);

            saveUsers();
            qDebug() << "Deleted playlist:" << playlistName;
            emit playlistsChanged();
            return true;
        }
    }

    qDebug() << "Playlist not found:" << playlistName;
    return false;
}

void UserManager::moveSongInPlaylist(QString playlistName, int fromIndex, int toIndex)
{
    if (!currentUser) return;

    for (int i = 0; i < currentUser->playlists.size(); ++i) {
        if (currentUser->playlists[i].name == playlistName) {

            // Reference to the list of songs
            QStringList &songs = currentUser->playlists[i].songs;

            // Check bounds
            if (fromIndex >= 0 && fromIndex < songs.size() &&
                toIndex >= 0 && toIndex < songs.size() &&
                fromIndex != toIndex) {

                // The Magic Move
                songs.move(fromIndex, toIndex);

                saveUsers();
                emit playlistsChanged(); // Refresh UI
                qDebug() << "Moved song in" << playlistName << "from" << fromIndex << "to" << toIndex;
            }
            return;
        }
    }
}
void UserManager::removeSongFromPlaylist(QString playlistName, int index)
{
    if (!currentUser) return;

    // 1. Find the playlist by name
    for (int i = 0; i < currentUser->playlists.size(); ++i) {
        if (currentUser->playlists[i].name == playlistName) {

            // 2. Check if index is valid for THIS playlist's song list
            if (index >= 0 && index < currentUser->playlists[i].songs.size()) {

                qDebug() << "Removing song at index" << index << "from" << playlistName;

                // 3. Remove the song
                currentUser->playlists[i].songs.removeAt(index);

                // 4. Save and Notify
                saveUsers();
                emit playlistsChanged();
            }
            return; // Stop looking after we found the playlist
        }
    }
    qDebug() << "Playlist not found:" << playlistName;
}

bool UserManager::renamePlaylist(QString oldName, QString newName)
{
    if (!currentUser || newName.isEmpty()) return false;

    // 1. Check if the NEW name is already taken
    for (const auto &p : currentUser->playlists) {
        if (p.name == newName) {
            qDebug() << "Rename failed: New name already exists.";
            return false;
        }
    }

    // 2. Find the OLD playlist and rename it
    for (int i = 0; i < currentUser->playlists.size(); ++i) {
        if (currentUser->playlists[i].name == oldName) {

            // Directly update the name property
            currentUser->playlists[i].name = newName;

            saveUsers();
            qDebug() << "Renamed playlist from" << oldName << "to" << newName;
            emit playlistsChanged();
            return true;
        }
    }

    qDebug() << "Rename failed: Old playlist not found.";
    return false;
}

QStringList UserManager::getUserPlaylistNames()
{
    QStringList names;
    if (!currentUser) return names;

    for (const Playlist &p : currentUser->playlists) {
        names.append(p.name);
    }
    return names;
}

QStringList UserManager::getSongsInPlaylist(QString playlistName)
{
    if (!currentUser) return QStringList();

    for (const Playlist &p : currentUser->playlists) {
        if (p.name == playlistName) {
            return p.songs;
        }
    }
    return QStringList();
}

QString UserManager::getDatabasePath()
{
    return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation) + "/users.json";
}

// 1. Set Rating (Personal)
void UserManager::setUserRating(QString songTitle, int rating)
{
    if (!currentUser) return;

    // Use custom insert
    currentUser->personalRatings.insert(songTitle, rating);

    saveUsers();
    qDebug() << currentUser->username << "rated" << songTitle << ":" << rating;
}

// 2. Get Rating (To show on UI)
int UserManager::getUserRating(QString songTitle)
{
    if (!currentUser) return 0;

    // Use custom get
    return currentUser->personalRatings.get(songTitle);
}

// 3. Send Song (Social)
QString UserManager::sendSong(QString receiverName, QString songTitle)
{
    if (!currentUser) return "Please login first.";

    User* receiver = userDatabase.search(receiverName);
    if (receiver == nullptr) return "User not found!";
    if (receiver == currentUser) return "You can't send songs to yourself!";

    // Format: "Song Name|From: SenderName"
    QString message = songTitle + "|From: " + currentUser->username;

    // FIX: Prepend so it appears at the TOP (Latest)
    receiver->inbox.prepend(message);

    // FIX: Increment notification
    receiver->unreadCount++;

    saveUsers();
    if (receiver == currentUser) emit unreadCountChanged();
    return "Sent to " + receiverName + "!";
}

void UserManager::deleteInboxMessage(int index)
{
    if (!currentUser) return;
    if (index >= 0 && index < currentUser->inbox.size()) {
        currentUser->inbox.removeAt(index);

        // Optional: If you delete an unread message, should count go down?
        // Let's assume yes for better UX.
        if (currentUser->unreadCount > 0) {
            currentUser->unreadCount--;
        }

        saveUsers();
        emit unreadCountChanged();
    }
}

// Decrease count by 1 (Called when playing a song)
void UserManager::decrementUnreadCount()
{
    if (currentUser && currentUser->unreadCount > 0) {
        currentUser->unreadCount--;
        saveUsers();
        emit unreadCountChanged();
    }
}

// 2. CLEAR NOTIFICATIONS
void UserManager::markInboxAsRead()
{
    if (currentUser) {
        currentUser->unreadCount = 0;
        saveUsers();
        emit unreadCountChanged();
    }
}

int UserManager::getUnreadCount()
{
    return currentUser ? currentUser->unreadCount : 0;
}

// src/logic/usermanager.cpp

bool UserManager::updateProfile(QString oldPass, QString newPass, QString newUsername)
{
    if (!currentUser) return false;

    // 1. Verify old password for security
    if (currentUser->password != oldPass) {
        qDebug() << "Update failed: Incorrect old password.";
        return false;
    }

    bool changesMade = false;

    // 2. Handle Username Change
    // We only update if it's not empty and DIFFERENT from the current one
    if (!newUsername.isEmpty() && newUsername != currentUser->username) {

        // CRITICAL: Check if this username is already taken by someone else
        // (Assuming you have a 'users' map or a function to check existence)
        if (userDatabase.search(newUsername)) {
            qDebug() << "Update failed: Username already exists.";
            return false;
        }

        // REMOVE old key and INSERT new key (to keep Map/Hash in sync)
        userDatabase.remove(currentUser->username);
        currentUser->username = newUsername;
        userDatabase.insert(newUsername, currentUser);
        emit currentUserChanged();

        changesMade = true;
    }

    // 3. Handle Password Change
    // Only update if newPass is not empty
    if (!newPass.isEmpty()) {
        currentUser->password = newPass;
        changesMade = true;
    }

    // 4. Save and Log
    if (changesMade) {
        saveUsers(); // Write to JSON immediately
        qDebug() << "Profile updated for" << currentUser->username;
        return true;
    }

    return true; // Return true if validation passed, even if no changes were actually requested
}

int UserManager::getPlaylistCount()
{
    if (!currentUser) return 0;
    return currentUser->playlists.size();
}

// 4. Get Inbox
QStringList UserManager::getInbox()
{
    QStringList list;
    if (currentUser) {
        // Convert QList to QStringList if needed, or just copy
        list = currentUser->inbox;
    }
    return list;
}

bool UserManager::registerUser(QString username, QString password)
{
    // O(1) Lookup: Check if user exists
    if(userDatabase.search(username) != nullptr) {
        qDebug() << "Registration failed: User already exists.";
        return false;
    }

    // Create and Insert
    User* newUser = new User(username, password);
    userDatabase.insert(username, newUser);

    saveUsers(); // Save immediately
    qDebug() << "User registered:" << username;
    return true;
}

bool UserManager::loginUser(QString username, QString password)
{

    if(userDatabase.search(username) == nullptr) {
        qDebug() << "Login failed: User not found.";
        return false;
    }

    // Verify Password
    User* foundUser = userDatabase.search(username);
    if (foundUser->password == password) {
        currentUser = foundUser;
        qDebug() << "Login successful:" << username;
        emit currentUserChanged();
        emit unreadCountChanged();
        return true;
    }

    qDebug() << "Login failed: Wrong password.";
    return false;
}

void UserManager::loadUsers()
{
    QFile file(getDatabasePath());
    if (!file.open(QIODevice::ReadOnly)) return;

    QByteArray data = file.readAll();
    file.close();

    QJsonDocument doc = QJsonDocument::fromJson(data);
    QJsonArray jsonArray = doc.array();

    int count = 0;
    for (const QJsonValue &value : jsonArray) {
        QJsonObject obj = value.toObject();
        QString u = obj["username"].toString();
        QString p = obj["password"].toString();

        if (!u.isEmpty()) {
            // FIX 1: Create the pointer explicitly so we can use it below
            User* newUser = new User(u, p);

            // --- LOAD RATINGS ---
            QJsonObject ratingsObj = obj["ratings"].toObject();
            for(auto it = ratingsObj.begin(); it != ratingsObj.end(); ++it) {
                newUser->personalRatings.insert(it.key(), it.value().toInt());
            } // <--- FIX 2: You were missing this closing brace!

            // --- LOAD INBOX ---
            QJsonArray inboxArray = obj["inbox"].toArray();
            for (const QJsonValue &val : inboxArray) {
                newUser->inbox.append(val.toString());
            }

            if (obj.contains("playlists")) {
                QJsonArray playArray = obj["playlists"].toArray();
                for (const QJsonValue &val : playArray) {
                    QJsonObject pObj = val.toObject();
                    Playlist p;
                    p.name = pObj["name"].toString();

                    QJsonArray songsArray = pObj["songs"].toArray();
                    for (const QJsonValue &sVal : songsArray) {
                        p.songs.append(sVal.toString());
                    }
                    newUser->playlists.append(p);
                }
            }

            if (obj.contains("unreadCount")) {
                newUser->unreadCount = obj["unreadCount"].toInt();
            }

            // FIX 3: NOW insert the fully populated user into the DB
            userDatabase.insert(u, newUser);
            count++;
        }
    }
    qDebug() << "Users loaded:" << count;
}

QString UserManager::getCurrentUser()
{
    if (currentUser) {
        return currentUser->username;
    }
    return "Guest";
}

void UserManager::saveUsers()
{
    QJsonArray jsonArray;

    // Use the helper to get list from custom table
    std::vector<User*> allUsers = userDatabase.getAllUsers();

    for (User* u : allUsers) {
        QJsonObject obj;
        obj["username"] = u->username;
        obj["password"] = u->password;
        // SAVE RATINGS (Custom Way)
        QJsonObject ratingsObj;

        // Get vector of pairs from custom hash
        std::vector<std::pair<QString, int>> allRatings = u->personalRatings.getAllRatings();

        for (const auto &pair : allRatings) {
            ratingsObj[pair.first] = pair.second;
        }
        obj["ratings"] = ratingsObj;

        // SAVE INBOX
        QJsonArray inboxArray;
        for (const QString &msg : u->inbox) {
            inboxArray.append(msg);
        }
        obj["inbox"] = inboxArray;
        QJsonArray playArray;
        for (const Playlist &p : u->playlists) {
            QJsonObject pObj;
            pObj["name"] = p.name;

            // Convert StringList to JsonArray
            QJsonArray songsArray;
            for (const QString &s : p.songs) songsArray.append(s);

            pObj["songs"] = songsArray;
            playArray.append(pObj);
        }
        obj["playlists"] = playArray;
        obj["unreadCount"] = u->unreadCount;

        jsonArray.append(obj);
    }

    QJsonDocument doc(jsonArray);
    QDir dir = QFileInfo(getDatabasePath()).absoluteDir();
    if (!dir.exists()) dir.mkpath(".");
    QFile file(getDatabasePath());
    if (file.open(QIODevice::WriteOnly)) {
        file.write(doc.toJson());
        file.close();
    }
}
