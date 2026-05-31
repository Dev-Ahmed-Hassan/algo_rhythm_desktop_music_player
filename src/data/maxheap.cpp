#include "maxheap.h"
#include <algorithm> // For std::swap

MaxHeap::MaxHeap() {}

bool MaxHeap::isEmpty() {
    return heapArray.empty();
}

void MaxHeap::push(Song* song)
{
    // 1. Add to the end
    heapArray.push_back(song);

    // 2. Float it up to its correct position
    heapifyUp(heapArray.size() - 1);
}

Song* MaxHeap::popMax()
{
    if (isEmpty()) return nullptr;

    // 1. The root is the max
    Song* maxSong = heapArray[0];

    // 2. Move the last element to the root
    heapArray[0] = heapArray.back();
    heapArray.pop_back();

    // 3. Sink it down to correct position
    if (!isEmpty()) {
        heapifyDown(0);
    }

    return maxSong;
}

void MaxHeap::heapifyUp(int index)
{
    if (index == 0) return; // Root has no parent

    int parentIndex = (index - 1) / 2;

    // If current is rated higher than parent, swap!
    if (heapArray[index]->rating > heapArray[parentIndex]->rating) {
        std::swap(heapArray[index], heapArray[parentIndex]);
        heapifyUp(parentIndex); // Recursively check up
    }
}

void MaxHeap::heapifyDown(int index)
{
    int leftChild = 2 * index + 1;
    int rightChild = 2 * index + 2;
    int largest = index;

    // Check Left
    if (leftChild < heapArray.size() &&
        heapArray[leftChild]->rating > heapArray[largest]->rating) {
        largest = leftChild;
    }

    // Check Right
    if (rightChild < heapArray.size() &&
        heapArray[rightChild]->rating > heapArray[largest]->rating) {
        largest = rightChild;
    }

    // If largest is not root, swap and continue down
    if (largest != index) {
        std::swap(heapArray[index], heapArray[largest]);
        heapifyDown(largest);
    }
}
