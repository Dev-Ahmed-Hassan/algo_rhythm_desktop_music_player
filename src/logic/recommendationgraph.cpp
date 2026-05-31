#include "recommendationgraph.h"
#include <algorithm> // For random shuffle (optional)
#include <QRandomGenerator>

RecommendationGraph::RecommendationGraph() {}

void RecommendationGraph::clear()
{
    genreHub.clear();
    artistHub.clear();
}

void RecommendationGraph::addSong(Song* song)
{
    if (!song) return;

    // 1. Add to Genre Hub (e.g., "Punjabi" -> [SongA, SongB])
    // We clean the string to ensure "Pop" and "pop" match
    QString cleanGenre = song->genre.toLower().trimmed();
    if (!cleanGenre.isEmpty() && cleanGenre != "unknown genre") {
        genreHub[cleanGenre].append(song);
    }

    // 2. Add to Artist Hub
    QString cleanArtist = song->artist.toLower().trimmed();
    if (!cleanArtist.isEmpty() && cleanArtist != "unknown artist") {
        artistHub[cleanArtist].append(song);
    }
}

QList<Song*> RecommendationGraph::getRecommendations(Song* currentSong)
{
    QList<Song*> recommendations;
    if (!currentSong) return recommendations;

    QString genre = currentSong->genre.toLower().trimmed();
    QString artist = currentSong->artist.toLower().trimmed();

    // 1. Get neighbors from Genre Hub
    if (genreHub.contains(genre)) {
        QList<Song*> genreMatches = genreHub[genre];
        for (Song* s : genreMatches) {
            // Don't recommend the song currently playing!
            if (s != currentSong && !recommendations.contains(s)) {
                recommendations.append(s);
            }
        }
    }

    // 2. Get neighbors from Artist Hub
    if (artistHub.contains(artist)) {
        QList<Song*> artistMatches = artistHub[artist];
        for (Song* s : artistMatches) {
            if (s != currentSong && !recommendations.contains(s)) {
                recommendations.append(s);
            }
        }
    }

    // 3. Shuffle (Optional: So you don't always see the same ones first)
    // Simple shuffle using random swaps
    for (int i = 0; i < recommendations.size(); ++i) {
        int j = QRandomGenerator::global()->bounded(recommendations.size());
        recommendations.swapItemsAt(i, j);
    }

    return recommendations;
}
