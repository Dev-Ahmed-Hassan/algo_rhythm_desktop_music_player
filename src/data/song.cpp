#include "song.h"

Song::Song(QString title, QString artist, QString genre, QString path, int duration)
{
    this->title = title;
    this->artist = artist;
    this->genre = genre; // <--- Assign it
    this->filePath = path;
    this->duration = duration;
    this->rating = 0;

    this->next = nullptr;
    this->prev = nullptr;
    this->left = nullptr;
    this->right = nullptr;
}
