#ifndef SONG_H
#define SONG_H

#include <QString>

class Song
{
public:
    // --- DATA ---
    QString title;
    QString artist;
    QString filePath;
    QString genre;
    int duration; // in seconds
    int rating;

    // --- POINTERS ---
    // For the Playlist (Doubly Linked List)
    Song* next;
    Song* prev;

    // For the Global Library (AVL Tree)
    Song* left;
    Song* right;

    // --- CONSTRUCTOR ---
    Song(QString title, QString artist, QString genre, QString path, int duration);

};

#endif // SONG_H
