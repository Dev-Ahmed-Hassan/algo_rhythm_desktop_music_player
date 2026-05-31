#ifndef CUSTOMSTACK_H
#define CUSTOMSTACK_H

#include "song.h"

struct StackNode {
    Song* songPointer;
    StackNode* next;
};

class CustomStack {
private:
    StackNode* topNode;
    int count;

public:
    CustomStack() {
        topNode = nullptr;
        count = 0;
    }

    void push(Song* song) {
        StackNode* newNode = new StackNode();
        newNode->songPointer = song;
        newNode->next = topNode;
        topNode = newNode;
        count++;
    }

    Song* pop() {
        if (isEmpty()) return nullptr;

        StackNode* temp = topNode;
        Song* data = temp->songPointer;

        topNode = topNode->next;
        delete temp;
        count--;

        return data;
    }

    Song* top() {
        if (isEmpty()) return nullptr;
        return topNode->songPointer;
    }

    // --- NEW: Clear Function ---
    void clear() {
        // Loop while the stack still has items
        while (topNode != nullptr) {
            StackNode* temp = topNode;   // Hold current node
            topNode = topNode->next;     // Move top to next
            delete temp;                 // Delete the holder node

        }
        count = 0;
    }

    bool isEmpty() { return topNode == nullptr; }
    int size() { return count; }
};

#endif // CUSTOMSTACK_H
