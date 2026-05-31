#ifndef USER_H
#define USER_H
#include "ratingshashtable.h"

#include <QString>
#include <QList>
#include "ratingshashtable.h"

struct Playlist {
    QString name;
    QStringList songs; // List of song titles
};

class User
{
public:
    QString username;
    QString password;

    // 1. Personal Ratings: Map "Song Title" -> Rating (1-5)
    RatingsHashTable personalRatings;

    // 2. The Inbox: List of song titles sent by friends
    // Format: "SongTitle|SenderName"
    QList<QString> inbox;

    // 3. Playlists
    QList<Playlist> playlists;

    // Track unread messages for the red dot
    int unreadCount = 0;

    // We will add a "Friends List" later for the social feature
    // QStringList friends;

    User(QString username, QString password);
};

#endif // USER_H
