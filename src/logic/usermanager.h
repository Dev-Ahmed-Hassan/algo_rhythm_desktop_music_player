#ifndef USERMANAGER_H
#define USERMANAGER_H

#include <QObject>
#include "../data/user.h"

// JSON for saving accounts
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include <QFile>
#include <QStandardPaths>
#include "../data/customhashtable.h"

class UserManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString currentUserName READ getCurrentUser NOTIFY currentUserChanged)
    Q_PROPERTY(int unreadCount READ getUnreadCount NOTIFY unreadCountChanged)
public:
    explicit UserManager(QObject *parent = nullptr);

    // 1. Sign Up (Returns true if successful, false if username taken)
    Q_INVOKABLE bool registerUser(QString username, QString password);

    // 2. Login (Returns true if match)
    Q_INVOKABLE bool loginUser(QString username, QString password);

    // 3. Get Current User Name (for UI)
    Q_INVOKABLE QString getCurrentUser();

    // PERSONALIZATION
    Q_INVOKABLE void setUserRating(QString songTitle, int rating);
    Q_INVOKABLE int getUserRating(QString songTitle);

    // SOCIAL
    // Returns status message (e.g., "Sent!", "User not found")
    Q_INVOKABLE QString sendSong(QString receiverName, QString songTitle);

    // Get inbox for UI
    Q_INVOKABLE QStringList getInbox();

    Q_INVOKABLE void clearAllData();

    // logout
    Q_INVOKABLE void logout();

    // profile page options
    Q_INVOKABLE bool updateProfile(QString oldPass, QString newPass, QString newUsername);
    Q_INVOKABLE int getPlaylistCount(); // Nice statistic to show

    // 4. Persistence
    void saveUsers();
    void loadUsers();

    // NOTIFICATIONS
    Q_INVOKABLE int getUnreadCount();
    Q_INVOKABLE void markInboxAsRead();
    Q_INVOKABLE void deleteInboxMessage(int index); // NEW
    Q_INVOKABLE void decrementUnreadCount();

    // --- PLAYLIST MANAGEMENT ---
    Q_INVOKABLE void createPlaylist(QString name);
    Q_INVOKABLE void addSongToUserPlaylist(QString playlistName, QString songTitle);
    Q_INVOKABLE QStringList getUserPlaylistNames(); // Returns ["Gym", "Chill", ...]
    Q_INVOKABLE QStringList getSongsInPlaylist(QString playlistName);
    Q_INVOKABLE bool deletePlaylist(QString playlistName);
    Q_INVOKABLE bool renamePlaylist(QString oldName, QString newName);
    Q_INVOKABLE void removeSongFromPlaylist(QString playlistName, int index);
    Q_INVOKABLE void moveSongInPlaylist(QString playlistName, int fromIndex, int toIndex);

private:

    User* currentUser; // Who is logged in right now?
    QString getDatabasePath();
    CustomHashTable userDatabase;

signals:
    void playlistsChanged();
    void currentUserChanged();
    void unreadCountChanged();
};



#endif // USERMANAGER_H
