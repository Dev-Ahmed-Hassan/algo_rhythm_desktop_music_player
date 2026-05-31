#include "customhashtable.h"

CustomHashTable::CustomHashTable() {
    count = 0;
    for (int i = 0; i < TABLE_SIZE; ++i) {
        table[i] = nullptr;
    }
}

CustomHashTable::~CustomHashTable() {
    clear();
}

int CustomHashTable::hashFunction(QString key) {
    int hash = 0;
    for (QChar c : key) {
        hash = (hash * 31 + c.unicode()) % TABLE_SIZE;
    }
    return hash;
}

void CustomHashTable::insert(QString key, User* value) {
    int index = hashFunction(key);
    HashNode* current = table[index];

    // Check if key already exists, update if so
    while (current != nullptr) {
        if (current->key == key) {
            current->value = value;
            return;
        }
        current = current->next;
    }

    // Insert new node at head
    HashNode* newNode = new HashNode(key, value);
    newNode->next = table[index];
    table[index] = newNode;
    count++;
}

User* CustomHashTable::search(QString key) {
    int index = hashFunction(key);
    HashNode* current = table[index];

    while (current != nullptr) {
        if (current->key == key) {
            return current->value;
        }
        current = current->next;
    }
    return nullptr; // Not found
}

void CustomHashTable::remove(QString key) {
    int index = hashFunction(key);
    HashNode* current = table[index];
    HashNode* prev = nullptr;

    while (current != nullptr) {
        if (current->key == key) {
            if (prev == nullptr) {
                table[index] = current->next;
            } else {
                prev->next = current->next;
            }
            delete current;
            count--;
            return;
        }
        prev = current;
        current = current->next;
    }
}

void CustomHashTable::clear() {
    for (int i = 0; i < TABLE_SIZE; ++i) {
        HashNode* current = table[i];
        while (current != nullptr) {
            HashNode* temp = current;
            current = current->next;
            delete temp;
        }
        table[i] = nullptr;
    }
    count = 0;
}

std::vector<User*> CustomHashTable::getAllUsers() {
    std::vector<User*> users;
    for (int i = 0; i < TABLE_SIZE; ++i) {
        HashNode* current = table[i];
        while (current != nullptr) {
            if (current->value != nullptr) {
                users.push_back(current->value);
            }
            current = current->next;
        }
    }
    return users;
}
