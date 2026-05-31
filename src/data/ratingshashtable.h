#ifndef RATINGSHASHTABLE_H
#define RATINGSHASHTABLE_H

#include <QString>
#include <vector>

// Structure for the Key-Value pair
struct RatingNode {
    QString songTitle;
    int rating;
    RatingNode* next; // For collision chaining

    RatingNode(QString k, int v) : songTitle(k), rating(v), next(nullptr) {}
};

class RatingsHashTable
{
public:
    RatingsHashTable(int capacity = 53); // Prime number
    ~RatingsHashTable();

    void insert(QString key, int value);
    int get(QString key); // Returns 0 if not found

    // Helper to get all data for Saving to JSON
    // Returns a vector of pairs: <Title, Rating>
    std::vector<std::pair<QString, int>> getAllRatings();

private:
    RatingNode** table;
    int capacity;
    int hashFunction(QString key);
};

#endif // RATINGSHASHTABLE_H
