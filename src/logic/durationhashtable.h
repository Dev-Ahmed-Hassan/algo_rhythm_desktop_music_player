#ifndef DURATIONHASHTABLE_H
#define DURATIONHASHTABLE_H

#include <QString>

// 1. Node now stores QString value (e.g., "3:45")
struct DurationNode {
    QString key;   // Song Title
    QString value; // Duration
    DurationNode* next;

    DurationNode(QString k, QString v) : key(k), value(v), next(nullptr) {}
};

class DurationHashTable
{
public:
    DurationHashTable();
    ~DurationHashTable();

    void insert(QString key, QString value);
    QString search(QString key); // Returns duration or empty string

private:
    static const int TABLE_SIZE = 100; // You might want to increase this for many songs
    DurationNode* table[TABLE_SIZE];

    int hashFunction(QString key);
};

#endif // DURATIONHASHTABLE_H
