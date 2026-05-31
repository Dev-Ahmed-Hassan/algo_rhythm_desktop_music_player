#ifndef RECOMMENDATIONGRAPH_H
#define RECOMMENDATIONGRAPH_H

#include "../data/song.h"
#include <QMap>
#include <QList>
#include <QString>

class RecommendationGraph
{
public:
    RecommendationGraph();

    // 1. Build the graph node by node
    void addSong(Song* song);

    // 2. Clear graph (used when reloading library)
    void clear();

    // 3. The Algorithm: Get related songs
    QList<Song*> getRecommendations(Song* currentSong);

private:
    // Adjacency Lists (The Hubs)
    // Key: Genre Name, Value: List of Songs in that genre
    QMap<QString, QList<Song*>> genreHub;

    // Key: Artist Name, Value: List of Songs by that artist
    QMap<QString, QList<Song*>> artistHub;
};

#endif // RECOMMENDATIONGRAPH_H
