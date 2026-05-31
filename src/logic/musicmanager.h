#ifndef MUSICMANAGER_H
#define MUSICMANAGER_H

#include <QObject>
#include <QMediaPlayer>
#include <QAudioOutput>
#include <QUrl>

#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include <QFile>
#include <QStandardPaths> // To find a safe place to save files

#include "../data/maxheap.h"
#include "../data/customstack.h"
#include "../data/song.h"
#include "../data/librarytree.h"
#include "recommendationgraph.h"
#include "durationhashtable.h"

class MusicManager : public QObject
{
    Q_OBJECT

public:
    explicit MusicManager(QObject *parent = nullptr);

    // --- UI COMMANDS ---
    Q_INVOKABLE void openFile(QString path);
    Q_INVOKABLE void importFolder(QString path);
    Q_INVOKABLE void addToPlaylist(QString path);
    Q_INVOKABLE void appendToQueue(QString title);
    Q_INVOKABLE void playSongWithRadio(QString title);
    Q_INVOKABLE void playNext(QString title); // Wipes future queue, adds this as next
    Q_INVOKABLE void playPlaylist(QStringList playlist, QString startingTitle);
    Q_INVOKABLE void playPause();
    Q_INVOKABLE void next();
    Q_INVOKABLE void prev();
    Q_INVOKABLE void undo();
    Q_INVOKABLE void searchAndPlay(QString title);
    Q_INVOKABLE QStringList searchSongs(QString keyword);
    Q_INVOKABLE QStringList getRecommendedTitles();
    Q_INVOKABLE QStringList getQueueTitles();   // Returns upcoming songs (Linked List)
    Q_INVOKABLE QStringList getHistoryTitles();
    Q_INVOKABLE void removeFromQueue(int index);
    Q_INVOKABLE void clearDatabase();
    //Q_INVOKABLE void toggleShuffle();
    Q_INVOKABLE void toggleLoop();
    //Q_INVOKABLE bool getShuffleState() { return isShuffle; }
    Q_INVOKABLE int getLoopState() { return loopMode; } // 0=None, 1=All, 2=One
    Q_INVOKABLE void shuffleQueue();
    Q_INVOKABLE void moveSongInQueue(int fromIndex, int toIndex);

    // Player Controls
    Q_INVOKABLE void setPosition(int position); // seek function
    Q_INVOKABLE int getPosition();
    Q_INVOKABLE int getDuration();
    Q_INVOKABLE void setVolume(int volume);
    Q_INVOKABLE void toggleMute();
    Q_INVOKABLE bool getMuted() { return audioOutput->isMuted(); }


    // User rates the CURRENT song
    Q_INVOKABLE void rateCurrentSong(int rating);

    // Play the highest rated song available
    Q_INVOKABLE void playSmartShuffle();
    Q_INVOKABLE void stop();

    // --- Save and Load ---
    Q_INVOKABLE void saveData();
    Q_INVOKABLE void loadData();

    // --- DATA GETTERS ---
    Q_INVOKABLE QString getCurrentTitle();
    Q_INVOKABLE void debugLibrary();
    Q_INVOKABLE QString getCurrentArtist();
    Q_INVOKABLE int getCurrentRating();
    Q_INVOKABLE QStringList getAllTitles();
    Q_INVOKABLE QString getSongArtist(const QString& title);
    Q_INVOKABLE QString getSongDuration(const QString& title);


    Q_INVOKABLE bool isPlaying();

public slots: void onDurationChanged(qint64 duration);

private:
    Song* currentSong;
    Song* playlistHead;
    Song* playlistTail;

    QString cleanTitle(QString rawName);

    QString getDatabasePath();

    // Custom Stack
    CustomStack historyStack;

    // Custom Library
    LibraryTree mainLibrary;

    QMediaPlayer* player;
    QAudioOutput* audioOutput;

    // Helper function
    void playCurrent();

    // ... inside public:
    Q_INVOKABLE void clearAllData();

    // Priority Queue
    MaxHeap smartPlaylist;

    // Graph (Hub-based Architecture!)
    RecommendationGraph smartGraph;

    void addToHistory(Song* song);

    DurationHashTable m_songDurations;

    //bool isShuffle = false;
    int loopMode = 0;

signals:

    void positionChanged(int position);
    void durationChanged(qint64 duration);
    void queueChanged();
    void libraryChanged();
    void currentSongChanged();
    void playbackStateChanged(bool isPlaying);
};



#endif // MUSICMANAGER_H
