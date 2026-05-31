# AlgoRythm Walkthrough

This walkthrough explains the main user flows in AlgoRythm, from launching the application to importing music, managing playback, creating playlists, and using recommendation features.

## 1. Launching the Application

After building the project, run the generated executable from the build directory.

Example executable path:

```text
build/Desktop-Debug/appAlgoRythm
```

On launch, AlgoRythm opens with the login and registration screen.

![Login screen](images/login.png)

## 2. Creating or Accessing an Account

AlgoRythm uses local user accounts stored on the system.

You can:

- register a new user,
- sign in with an existing account,
- update profile information,
- and receive shared songs through the local inbox.

This account system is backed by a custom hash table implementation, allowing fast lookup of user records.

## 3. Importing Music

After signing in, open the library section and import music into the application.

AlgoRythm supports two import options:

1. import a single audio file,
2. scan a folder containing multiple audio files.

Supported formats include:

```text
.mp3
.wav
.ogg
.m4a
.flac
```

For best metadata detection when importing from a folder, name files using the following format:

```text
Artist - Title - Genre.ext
```

Example:

```text
The Weeknd - Blinding Lights - Synthpop.mp3
```

![Import music](images/import.png)

Imported tracks are added to the internal music library.

## 4. Browsing the Library

The library view displays the imported tracks and their available metadata.

![Music library](images/library.png)

Internally, the music library is stored using a Binary Search Tree. This allows tracks to be inserted, searched, and traversed in an ordered way.

From the library, you can:

- view imported tracks,
- search by title,
- add tracks to the playback queue,
- add tracks to playlists,
- and start playback.

## 5. Searching for Tracks

Use the search bar to find songs by title.

Search results can be used to quickly locate a track without manually scrolling through the full library.

The search feature demonstrates tree-based lookup behavior. In average cases, the Binary Search Tree provides efficient lookup, while the worst-case behavior remains visible if the tree becomes unbalanced.

## 6. Playing Music

The main player controls allow you to:

- play and pause tracks,
- skip to the next track,
- seek within the current track,
- mute audio,
- adjust volume,
- enable shuffle,
- and enable repeat.

![Playback controls](images/playback.png)

Playback is managed by the application logic layer, while Qt Multimedia handles the actual audio output.

## 7. Managing the Playback Queue

The active queue controls which songs will play next.

AlgoRythm represents the queue using a doubly linked list. Each song keeps links to the previous and next song, which allows efficient local insertion and removal.

From the queue, you can:

- add tracks,
- remove tracks,
- reorder upcoming songs,
- move through previous and next tracks,
- and undo recent queue actions.

![Playback queue](images/queue.png)

This structure is useful for a music player because queue operations often happen near the currently playing song rather than across the entire collection.

## 8. Using Shuffle and Repeat

AlgoRythm includes shuffle and repeat playback modes.

The smart shuffle logic uses a max heap to prioritize tracks. This demonstrates how heap-based structures can be used when the application needs quick access to the highest-priority item.

Repeat mode changes the playback behavior once the current track or queue reaches the end.

## 9. Creating and Managing Playlists

The playlist feature allows you to organize tracks into custom collections.

You can:

- create a playlist,
- add tracks from the library,
- remove tracks from a playlist,
- and save playlist data locally.

![Playlists](images/playlists.png)

Playlists make the application feel closer to a real music-library system while still keeping the data local and easy to inspect.

## 10. Recommendation Radio

AlgoRythm includes a graph-based recommendation feature.

The recommendation graph connects songs through shared artist and genre relationships. When radio mode starts from a track, artist, or genre, the application explores related graph connections to find similar tracks.

Relevant implementation files:

```text
src/logic/recommendationgraph.*
```

This feature demonstrates how graphs can represent relationships between entities and support recommendation-style behavior.

## 11. Sharing Songs Through the Inbox

AlgoRythm supports local song sharing between users.

A user can share a song with another registered local user. The shared item appears in the recipient's inbox.

![Inbox](images/inbox.png)

This feature connects the user-account system with the music library and adds a social-style interaction without requiring a network backend.

## 12. Viewing History and Undoing Actions

Playback history and undo behavior are implemented using a linked stack.

A stack is suitable here because the most recent action is usually the first one the user wants to undo.

You can use this system to:

- review recently played tracks,
- track playback history,
- and undo recent queue actions.

![History](images/history.png)

Relevant implementation file:

```text
src/data/customstack.h
```

## 13. Developer-Focused Code Areas

The main data structure and algorithm implementations are located in:

```text
src/data/
src/logic/
```

Important files include:

| File | Purpose |
| --- | --- |
| `librarytree.*` | Binary Search Tree for the music library |
| `song.*` | Song model and linked-list queue structure |
| `maxheap.*` | Heap logic for priority-based shuffle |
| `customstack.h` | Stack used for history and undo |
| `customhashtable.*` | Hash table used for local user records |
| `durationhashtable.*` | Hash table for formatted duration lookup |
| `recommendationgraph.*` | Graph-based artist and genre recommendations |
| `musicmanager.*` | Playback and queue management logic |

## 14. Troubleshooting

### Audio does not play

Make sure Qt Multimedia is installed correctly for your Qt kit. Some systems require additional multimedia backends or codecs.

### QML errors appear on startup

Run the project from Qt Creator and check the application output panel. QML warnings usually point to missing imports, incorrect file paths, or kit configuration issues.

### Imported songs do not show correct metadata

Use the recommended filename format:

```text
Artist - Title - Genre.ext
```

Also confirm that the file extension is one of the supported audio formats.

### Application does not build

Check that:

- Qt 6.8 or newer is installed,
- the selected kit supports C++17,
- required Qt modules are available,
- and CMake is configured from the repository root.

## 15. Summary

AlgoRythm demonstrates how core data structures can support real application features:

| Feature | Data Structure |
| --- | --- |
| Music library search | Binary Search Tree |
| Playback queue | Doubly Linked List |
| Smart shuffle | Max Heap |
| History and undo | Stack |
| Local user accounts | Hash Table |
| Track duration lookup | Hash Table |
| Recommendations | Graph |

The project is both a working desktop music player and a practical demonstration of how data structures can be integrated into a user-facing application.