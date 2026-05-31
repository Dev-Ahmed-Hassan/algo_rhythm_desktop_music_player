cmake_minimum_required(VERSION 3.16)

project(AlgoRythm VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Quick QuickControls2 Multimedia)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appAlgoRythm
    main.cpp
    spotify.ico
)

# Organized into distinct blocks: QML_FILES, SOURCES, and RESOURCES
qt_add_qml_module(appAlgoRythm
    URI AlgoRythm
    VERSION 1.0
    QML_FILES
        ModernDashboard.qml
        HomeView.qml
        LibraryView.qml
        SearchResultsView.qml
        LoginView.qml
        Pivot.qml
        ProfileView.qml
    SOURCES
        src/data/song.h src/data/song.cpp
        src/logic/musicmanager.h src/logic/musicmanager.cpp
        src/data/customstack.h
        src/data/librarytree.h src/data/librarytree.cpp
        src/data/maxheap.h src/data/maxheap.cpp
        src/logic/recommendationgraph.h src/logic/recommendationgraph.cpp
        src/data/user.h src/data/user.cpp
        src/data/customhashtable.h src/data/customhashtable.cpp
        src/logic/usermanager.h src/logic/usermanager.cpp
        src/data/ratingshashtable.h src/data/ratingshashtable.cpp
        src/logic/durationhashtable.h src/logic/durationhashtable.cpp
    RESOURCES
        assets/icons/add.png
        assets/icons/add-list.png
        assets/icons/album.png
        assets/icons/album_placeholder.png
        assets/icons/avatar.png
        assets/icons/library_music.png
        assets/icons/lock.png
        assets/icons/music_note.png
        assets/icons/next.png
        assets/icons/pause.png
        assets/icons/play_filled.png
        assets/icons/previous.png
        assets/icons/queue.png
        assets/icons/repeat.png
        assets/icons/repeat_one.png
        assets/icons/repeat_zero.png
        assets/icons/shuffle.png
        assets/icons/spotify.png
        assets/icons/user.png
        assets/icons/volume-mute.png
        assets/icons/volume-up.png
        assets/icons/search.png
        assets/icons/settings.png
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appAlgoRythm PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appAlgoRythm
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appAlgoRythm
    PRIVATE Qt6::Quick
    PRIVATE Qt6::QuickControls2
    PRIVATE Qt6::Multimedia
    PRIVATE Qt6::Core
)

include(GNUInstallDirs)
install(TARGETS appAlgoRythm
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
