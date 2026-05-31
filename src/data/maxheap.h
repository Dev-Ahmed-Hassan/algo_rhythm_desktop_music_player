#ifndef MAXHEAP_H
#define MAXHEAP_H

#include "song.h"
#include <vector> // We use a vector to represent the Heap Array

class MaxHeap
{
public:
    MaxHeap();

    // 1. Insert a song into the priority queue
    void push(Song* song);

    // 2. Extract the highest rated song
    Song* popMax();

    // 3. Helper to check size
    bool isEmpty();

private:
    std::vector<Song*> heapArray;

    // Helpers to re-organize the heap after changes
    void heapifyUp(int index);
    void heapifyDown(int index);
};

#endif // MAXHEAP_H
