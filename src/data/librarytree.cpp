#include "librarytree.h"
#include <QDebug>

LibraryTree::LibraryTree()
{
    root = nullptr;
}

QList<Song*> LibraryTree::getAllSongs()
{
    QList<Song*> list;
    collectAll(root, list);
    return list;
}



void LibraryTree::collectAll(Song* node, QList<Song*>& list)
{
    if (node == nullptr) return;

    // 1. Left
    collectAll(node->left, list);

    // 2. Center (Add to list)
    list.append(node);

    // 3. Right
    collectAll(node->right, list);
}

QList<Song*> LibraryTree::findAll(QString keyword)
{
    QList<Song*> results;
    findAllRecursive(root, keyword, results);
    return results;
}

void LibraryTree::findAllRecursive(Song* node, QString keyword, QList<Song*>& results)
{
    if (node == nullptr) return;

    // 1. Check Left Branch
    findAllRecursive(node->left, keyword, results);

    // 2. Check Current Node
    // "CaseInsensitive" means 'linkin' finds 'Linkin Park'
    if (node->title.contains(keyword, Qt::CaseInsensitive)) {
        results.append(node);
    }

    // 3. Check Right Branch
    findAllRecursive(node->right, keyword, results);
}

// Clears the entire tree and frees memory
void LibraryTree::clear() {
    clearRecursive(root); // Delete all nodes
    root = nullptr;       // Reset root
}

// Helper: Post-Order Traversal (Left -> Right -> Delete Node)
void LibraryTree::clearRecursive(Song* node) {
    if (node == nullptr) return;

    clearRecursive(node->left);
    clearRecursive(node->right);

    delete node; // Delete the actual Song object
}

void LibraryTree::printAll()
{
    qDebug() << "=== STARTING LIBRARY DUMP ===";
    if (root == nullptr) {
        qDebug() << "Tree is Empty!";
    } else {
        printInOrder(root);
    }
    qDebug() << "=== END OF DUMP ===";
}

void LibraryTree::printInOrder(Song* node)
{
    if (node == nullptr) return;

    // 1. Visit Left
    printInOrder(node->left);

    // 2. Visit Root (Print Title AND Rating)

    qDebug() << "Song:" << node->title << "| Genre:" << node->genre << "| Rating:" << node->rating << "/ 5";

    // 3. Visit Right
    printInOrder(node->right);
}

Song* LibraryTree::search(QString title)
{
    return searchRecursive(root, title);
}

Song* LibraryTree::searchRecursive(Song* node, QString title)
{
    // 1. Dead End
    if (node == nullptr) {
        qDebug() << "Search reached dead end. Song not found.";
        return nullptr;
    }

    // 2. Compare
    int comparison = QString::compare(title, node->title, Qt::CaseInsensitive);

    // 3. Log the decision (CRITICAL FOR DEBUGGING)
    qDebug() << "Visiting:" << node->title << "| Looking for:" << title;

    if (comparison == 0) {
        qDebug() << ">>> FOUND MATCH!";
        return node;
    }

    if (comparison < 0) {
        qDebug() << "   Target is smaller. Going LEFT.";
        return searchRecursive(node->left, title);
    }
    else {
        qDebug() << "   Target is larger. Going RIGHT.";
        return searchRecursive(node->right, title);
    }
}


void LibraryTree::addSong(QString title, QString artist, QString genre, QString path, int duration)
{
    // 1. Create the new node (Memory Allocation)
    Song* newSong = new Song(title, artist, genre, path, duration);

    // 2. Insert it into the correct spot
    insertRecursive(root, newSong);
}

// THE RECURSIVE LOGIC
void LibraryTree::insertRecursive(Song*& node, Song* newSong)
{
    // Base Case: Empty spot found -> Insert here
    if (node == nullptr) {
        node = newSong;
        return;
    }

    // Compare Titles
    int comparison = QString::compare(newSong->title, node->title, Qt::CaseInsensitive);

    if (comparison < 0) {
        // New song is smaller -> Go Left
        insertRecursive(node->left, newSong);
    }
    else if (comparison > 0) {
        // New song is larger -> Go Right
        insertRecursive(node->right, newSong);
    }
    else {
        // CASE: comparison == 0 (Titles are identical)
        // DUPLICATE FOUND! Do not insert.
        // We delete the new object to prevent memory leaks since we aren't using it.
        delete newSong;
        return;
    }
}
