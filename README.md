# AlgoRythm

![C++17](https://img.shields.io/badge/C%2B%2B-17-blue)
![Qt 6](https://img.shields.io/badge/"Qt-6.x"-orange)
![CMake](https://img.shields.io/badge/Build-CMake-orange)
![DSA Project](https://img.shields.io/badge/Focus-Data%20Structures%20%26%20Algorithms-purple)

**AlgoRythm** is a desktop music player built with **Qt 6, QML, and C++**.  
It combines a modern local music-library experience with custom implementations of classic data structures used in real application features such as search, playback queues, undo history, smart shuffle, authentication, and recommendations.

This project was developed as a **Data Structures and Algorithms Lab final project**, with the goal of showing how core DSA concepts can be applied beyond isolated console-based examples.

![AlgoRythm dashboard](images/dashboard.png)

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Screenshots](#screenshots)
- [Data Structures Used](#data-structures-used)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Build and Run](#build-and-run)
- [Music Import Format](#music-import-format)
- [Project Scope](#project-scope)
- [Walkthrough](#walkthrough)

## Overview

AlgoRythm is designed as a local desktop music player where users can:

- create local accounts,
- import audio files,
- browse and search a music library,
- manage playback queues and playlists,
- receive graph-based recommendations,
- share tracks with other local users,
- and review playback history.

Behind the interface, the application uses custom C++ data structures to demonstrate how algorithmic choices affect real features and performance.

## Features

### User Management

- Register and sign in with local user accounts
- Update profile information
- Store user data locally using JSON-based persistence
- Share songs with another local user through an inbox system

### Music Library

- Import individual audio files
- Scan folders for supported audio formats
- Store imported tracks in a searchable library
- Search tracks by title
- Display track metadata such as title, artist, genre, and duration

### Playback

- Play, pause, seek, skip, and mute tracks
- Adjust playback volume
- Use shuffle and repeat modes
- Maintain an active playback queue
- Reorder and remove tracks from the queue

### Playlists

- Create custom playlists
- Add and remove tracks
- Save playlist data locally

### History and Undo

- Track listening history
- Undo recent queue-related actions using stack-based logic

### Recommendations

- Generate recommendation radio based on artist and genre relationships
- Connect related songs through a graph-based recommendation structure

## Screenshots

| Login | Dashboard |
| --- | --- |
| ![Login screen](images/login.png) | ![Dashboard](images/dashboard.png) |

| Library | Profile and Inbox |
| --- | --- |
| ![Music library](images/library.png) | ![Profile and inbox](images/profile.png) |

## Data Structures Used

AlgoRythm intentionally implements several core data structures in C++ instead of relying entirely on framework-provided containers. Each structure is connected to a visible application feature.

| Data Structure | Implementation Files | Application Role | Complexity |
| --- | --- | --- | --- |
| Binary Search Tree | `src/data/librarytree.*` | Stores the music library and supports title-based lookup and ordered traversal | Average lookup: `O(log n)`, worst case: `O(n)` |
| Doubly Linked List | `src/data/song.*`, `src/logic/musicmanager.*` | Represents the playback queue using `next` and `prev` links | Local insertion/removal: `O(1)` |
| Max Heap | `src/data/maxheap.*` | Prioritizes tracks for smart shuffle behavior | Insert/remove max: `O(log n)` |
| Linked Stack | `src/data/customstack.h` | Tracks playback history and undo operations | Push/pop: `O(1)` |
| Chained Hash Table | `src/data/customhashtable.*` | Stores user accounts with collision handling | Average access: `O(1)` |
| Duration Hash Table | `src/logic/durationhashtable.*` | Stores formatted track durations for quick lookup | Average access: `O(1)` |
| Recommendation Graph | `src/logic/recommendationgraph.*` | Connects tracks through artist and genre hubs for recommendations | Depends on connected hub size |

The library uses a straightforward Binary Search Tree rather than a self-balancing tree. This was a deliberate academic choice: it keeps the implementation understandable while making average-case and worst-case behavior easier to observe.

## Tech Stack

| Layer | Technology |
| --- | --- |
| User Interface | Qt Quick, QML, Qt Quick Controls |
| Backend | C++17 |
| Audio Playback | Qt Multimedia |
| Build System | CMake |
| Persistence | Local JSON files |
| Platform | Desktop |

## Project Structure

```text
.
├── assets/icons/              # UI icons and visual assets
├── images/                    # README and walkthrough screenshots
├── Music/                     # Local runtime music files, ignored by Git
├── src/data/                  # Core data structures and models
├── src/logic/                 # Playback, recommendations, and user logic
├── CMakeLists.txt             # CMake build configuration
├── LoginView.qml              # Login and registration interface
├── ModernDashboard.qml        # Main application dashboard
└── Pivot.qml                  # Application entry view
```

## Build and Run

### Requirements

Make sure the following are installed:

- CMake `3.16` or newer
- Qt `6.8` or newer
- Qt modules:
  - `Core`
  - `Quick`
  - `QuickControls2`
  - `Multimedia`
- A C++17-compatible compiler

### Build from Terminal

```bash
cmake -S . -B build/local
cmake --build build/local --config Release
```

After building, run the generated executable from the build directory.

On most systems, the executable will be named:

```text
appAlgoRythm
```

On Windows, it may appear as:

```text
appAlgoRythm.exe
```

### Build with Qt Creator

You can also open the root `CMakeLists.txt` file directly in Qt Creator, select a desktop Qt 6.8+ kit, configure the project, and run it from the IDE.

## Music Import Format

AlgoRythm supports the following audio formats:

```text
.mp3
.wav
.ogg
.m4a
.flac
```

For predictable metadata parsing when scanning a folder, use this naming format:

```text
Artist - Title - Genre.ext
```

Example:

```text
Daft Punk - Get Lucky - Pop.mp3
```

Local music files are intentionally excluded from Git to keep the repository lightweight and to avoid redistributing copyrighted audio.

## Project Scope

AlgoRythm is a local desktop application. It does not use online streaming services, remote authentication, or cloud storage. The focus is on applying data structures to a practical music-player environment.

The main academic goals were to demonstrate:

- how search can be backed by a tree structure,
- how queues can be modeled using linked lists,
- how undo and history can be implemented using stacks,
- how hash tables support fast account and metadata lookup,
- how heaps can prioritize playback behavior,
- and how graphs can model recommendation relationships.

## Walkthrough

A step-by-step usage guide is available here:

[View the walkthrough](WALKTHROUGH.md)

## Notes

This project was created for academic purposes, but the architecture is designed to resemble a real desktop application. The codebase separates UI, data structures, and application logic so that each part can be understood and extended independently.