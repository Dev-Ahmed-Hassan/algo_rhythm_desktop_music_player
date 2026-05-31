#include "ratingshashtable.h"

RatingsHashTable::RatingsHashTable(int capacity)
{
    this->capacity = capacity;
    table = new RatingNode*[capacity];
    for (int i = 0; i < capacity; i++) {
        table[i] = nullptr;
    }
}

RatingsHashTable::~RatingsHashTable()
{
    for (int i = 0; i < capacity; i++) {
        RatingNode* entry = table[i];
        while (entry != nullptr) {
            RatingNode* prev = entry;
            entry = entry->next;
            delete prev;
        }
    }
    delete[] table;
}

int RatingsHashTable::hashFunction(QString key)
{
    unsigned long hash = 0;
    int p = 31;
    std::string s = key.toStdString();
    for (char c : s) {
        hash = (hash * p) + c;
    }
    return hash % capacity;
}

void RatingsHashTable::insert(QString key, int value)
{
    int index = hashFunction(key);
    RatingNode* entry = table[index];

    // Check if key exists (Update it)
    while (entry != nullptr) {
        if (entry->songTitle == key) {
            entry->rating = value;
            return;
        }
        entry = entry->next;
    }

    // Insert new node at head (simple collision handling)
    RatingNode* newNode = new RatingNode(key, value);
    newNode->next = table[index];
    table[index] = newNode;
}

int RatingsHashTable::get(QString key)
{
    int index = hashFunction(key);
    RatingNode* entry = table[index];

    while (entry != nullptr) {
        if (entry->songTitle == key) {
            return entry->rating;
        }
        entry = entry->next;
    }
    return 0; // Default if not rated
}

std::vector<std::pair<QString, int>> RatingsHashTable::getAllRatings()
{
    std::vector<std::pair<QString, int>> list;
    for (int i = 0; i < capacity; i++) {
        RatingNode* entry = table[i];
        while (entry != nullptr) {
            list.push_back({entry->songTitle, entry->rating});
            entry = entry->next;
        }
    }
    return list;
}
