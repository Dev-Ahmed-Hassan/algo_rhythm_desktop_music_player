#include "durationhashtable.h"

DurationHashTable::DurationHashTable() {
    for (int i = 0; i < TABLE_SIZE; ++i) {
        table[i] = nullptr;
    }
}

DurationHashTable::~DurationHashTable() {
    for (int i = 0; i < TABLE_SIZE; ++i) {
        DurationNode* entry = table[i];
        while (entry != nullptr) {
            DurationNode* prev = entry;
            entry = entry->next;
            delete prev;
        }
        table[i] = nullptr;
    }
}

int DurationHashTable::hashFunction(QString key) {
    int hash = 0;
    // Simple hash: sum of ASCII values
    for (QChar c : key) {
        hash += c.unicode();
    }
    return hash % TABLE_SIZE;
}

void DurationHashTable::insert(QString key, QString value) {
    int hashVal = hashFunction(key);
    DurationNode* prev = nullptr;
    DurationNode* entry = table[hashVal];

    while (entry != nullptr) {
        if (entry->key == key) {
            entry->value = value; // Update existing duration
            return;
        }
        prev = entry;
        entry = entry->next;
    }

    entry = new DurationNode(key, value);
    if (prev == nullptr) {
        table[hashVal] = entry;
    } else {
        prev->next = entry;
    }
}

QString DurationHashTable::search(QString key) {
    int hashVal = hashFunction(key);
    DurationNode* entry = table[hashVal];

    while (entry != nullptr) {
        if (entry->key == key) {
            return entry->value;
        }
        entry = entry->next;
    }
    return ""; // Return empty if not found
}
