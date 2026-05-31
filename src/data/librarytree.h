#ifndef LIBRARYTREE_H
#define LIBRARYTREE_H

#include "song.h"
#include <QString>

class LibraryTree
{
public:
    LibraryTree();

    // The Main Public Function
    void addSong(QString title, QString artist, QString genre, QString path, int duration);
    // Search Function
    Song* search(QString title);

    void printAll();

    QList<Song*> findAll(QString keyword);

    QList<Song*> getAllSongs();

    void clear();



private:
    Song* root; // The top of the tree

    // Recursive Helper Function
    // Pass 'node' by reference (Song*&) so we can modify the pointer itself
    void insertRecursive(Song*& node, Song* newSong);

    Song* searchRecursive(Song* node, QString title);

    void printInOrder(Song* node);

    void findAllRecursive(Song* node, QString keyword, QList<Song*>& results);

    void collectAll(Song* node, QList<Song*>& list);

    void clearRecursive(Song* node);

};

#endif // LIBRARYTREE_H
