#ifndef CUSTOMHASHTABLE_H
#define CUSTOMHASHTABLE_H

#include <QString>
#include <vector>
#include "user.h" // Necessary to know what a User is

struct HashNode {
    QString key;
    User* value; // Storing User pointer instead of int
    HashNode* next;

    HashNode(QString k, User* v) : key(k), value(v), next(nullptr) {}
};

class CustomHashTable
{
public:
    CustomHashTable();
    ~CustomHashTable();

    void insert(QString key, User* value);
    User* search(QString key);
    void remove(QString key);
    void clear();

    // The function UserManager was looking for
    std::vector<User*> getAllUsers();

private:
    static const int TABLE_SIZE = 100;
    HashNode* table[TABLE_SIZE];
    int count;

    int hashFunction(QString key);
};

#endif // CUSTOMHASHTABLE_H
