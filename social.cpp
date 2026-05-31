// NexaFeed_Final.cpp
// Compile: g++ -std=c++17 NexaFeed_Final.cpp -o NexaFeed
// Run: ./NexaFeed
// Clear-screen behavior: Option 2 (show result -> Press Enter -> clear)

#include <iostream>
#include <string>
#include <vector>
#include <ctime>
#include <algorithm>
#include <limits>

using namespace std;

// ----------------- ANSI color helpers -----------------
const string RESET  = "\033[0m";
const string BOLD   = "\033[1m";
const string BLUE   = "\033[1;34m";
const string GREEN  = "\033[1;32m";
const string YELLOW = "\033[1;33m";
const string RED    = "\033[1;31m";

// ----------------- Clear screen -----------------------
void clearScreen() {
#ifdef _WIN32
    system("cls");
#else
    // Use ANSI escape to clear (more portable in many terminals) + fallback to system clear
    cout << "\033[2J\033[1;1H";
    // system("clear"); // optional fallback
#endif
}

// ----------------- Pause / Continue -------------------
void pressEnterToContinueAndClear() {
    cout << "\nPress Enter to continue...";
    // consume any leftover input first
    cin.ignore(std::numeric_limits<std::streamsize>::max(), '\n');
    // wait for user
    cin.get();
    clearScreen();
}

// safe read int (avoids leaving newline)
int readInt() {
    int x;
    while (true) {
        if (cin >> x) {
            cin.ignore(std::numeric_limits<std::streamsize>::max(), '\n');
            return x;
        } else {
            cout << RED << "Invalid input. Please enter a number: " << RESET;
            cin.clear();
            cin.ignore(std::numeric_limits<std::streamsize>::max(), '\n');
        }
    }
}

// colored header printing (does NOT clear)
void printHeader(const string &title, const string &subtitle = "") {
    cout << "\n" << BLUE << string(60, '=') << RESET << "\n";
    cout << BOLD << GREEN << title << RESET << "\n";
    if (!subtitle.empty()) cout << YELLOW << subtitle << RESET << "\n";
    cout << BLUE << string(60, '=') << RESET << "\n";
}

// ==================== NODE CLASSES ====================

class PostNode {
public:
    int postId;
    string content;
    string author;
    int likes;
    time_t timestamp;
    vector<string> comments;
    PostNode* next;

    PostNode(int id, const string &cnt, const string &auth) {
        postId = id;
        content = cnt;
        author = auth;
        likes = 0;
        timestamp = time(nullptr);
        next = nullptr;
    }

    void displayPost() const {
        cout << "\n" << BOLD << "=== Post ID: " << postId << " ===" << RESET << endl;
        cout << "Author : " << author << endl;
        cout << "Content: " << content << endl;
        cout << "Likes  : " << likes << endl;
        // ctime returns a string with newline at end
        cout << "Time   : " << ctime(const_cast<time_t*>(&timestamp));
        if (!comments.empty()) {
            cout << "Comments:" << endl;
            for (const auto& c : comments) cout << " - " << c << endl;
        }
        cout << string(22, '=') << endl;
    }
};

class UserNode {
public:
    string username;
    string password;
    string profileInfo;
    UserNode* next;

    UserNode(const string &uname, const string &pwd) {
        username = uname;
        password = pwd;
        profileInfo = "No profile information yet.";
        next = nullptr;
    }
};

class FriendNode {
public:
    string friendName;
    FriendNode* next;
    FriendNode(const string &name) {
        friendName = name;
        next = nullptr;
    }
};

class StackNode {
public:
    PostNode* post;
    StackNode* next;
    StackNode(PostNode* p) { post = p; next = nullptr; }
};

class ActionNode {
public:
    string actionType;
    PostNode* post;
    string additionalInfo;
    ActionNode* next;
    ActionNode(const string &type, PostNode* p, const string &info = "") {
        actionType = type; post = p; additionalInfo = info; next = nullptr;
    }
};

// ==================== CUSTOM DATA STRUCTURES ====================

class PostLinkedList {
private:
    PostNode* head;
    PostNode* tail;
    int size;

public:
    PostLinkedList() : head(nullptr), tail(nullptr), size(0) {}
    ~PostLinkedList() {
        PostNode* current = head;
        while (current) {
            PostNode* nxt = current->next;
            delete current;
            current = nxt;
        }
    }

    void addPost(PostNode* newPost) {
        if (!newPost) return;
        newPost->next = nullptr;
        if (!head) head = tail = newPost;
        else { tail->next = newPost; tail = newPost; }
        ++size;
    }

    PostNode* removePost(int postId) {
        PostNode* cur = head; PostNode* prev = nullptr;
        while (cur && cur->postId != postId) { prev = cur; cur = cur->next; }
        if (!cur) return nullptr;
        if (!prev) head = cur->next; else prev->next = cur->next;
        if (cur == tail) tail = prev;
        cur->next = nullptr; --size;
        return cur; // caller owns returned node
    }

    PostNode* searchPost(int postId) const {
        PostNode* cur = head;
        while (cur) { if (cur->postId == postId) return cur; cur = cur->next; }
        return nullptr;
    }

    PostNode* getPostAtIndex(int idx) const {
        if (idx < 0 || idx >= size) return nullptr;
        PostNode* cur = head;
        for (int i = 0; i < idx; ++i) cur = cur->next;
        return cur;
    }

    int getSize() const { return size; }

    void displayAllPosts() const {
        if (!head) { cout << "No posts available!\n"; return; }
        PostNode* cur = head;
        while (cur) { cur->displayPost(); cur = cur->next; }
    }

    // Returns vector of pointers to posts (non-owning)
    vector<PostNode*> toVector() const {
        vector<PostNode*> v;
        PostNode* cur = head;
        while (cur) { v.push_back(cur); cur = cur->next; }
        return v;
    }
};

// Queue uses PostNode pointers but does not own them (PostLinkedList owns posts)
class FeedQueue {
private:
    PostNode* front;
    PostNode* rear;
    int size;

public:
    FeedQueue() : front(nullptr), rear(nullptr), size(0) {}
    ~FeedQueue() {
        // DO NOT delete PostNode objects here — ownership is with PostLinkedList.
        front = rear = nullptr;
        size = 0;
    }

    void enqueue(PostNode* post) {
        if (!post) return;
        post->next = nullptr; // ensure
        if (!rear) front = rear = post;
        else { rear->next = post; rear = post; }
        ++size;
    }

    PostNode* dequeue() {
        if (!front) return nullptr;
        PostNode* temp = front;
        front = front->next;
        if (!front) rear = nullptr;
        --size;
        temp->next = nullptr;
        return temp;
    }

    bool isEmpty() const { return front == nullptr; }
    int getSize() const { return size; }

    void displayFeed() const {
        if (isEmpty()) { cout << "Feed is empty!\n"; return; }
        PostNode* cur = front;
        int idx = 1;
        while (cur) {
            cout << "\n--- Feed Item " << idx++ << " ---\n";
            cur->displayPost();
            cur = cur->next;
        }
    }
};

// Navigation stack owns StackNode but not PostNode
class NavigationStack {
private:
    StackNode* top;
    int size;
public:
    NavigationStack() : top(nullptr), size(0) {}
    ~NavigationStack() {
        while (top) {
            StackNode* tmp = top;
            top = top->next;
            delete tmp;
        }
    }
    void push(PostNode* p) { StackNode* n = new StackNode(p); n->next = top; top = n; ++size; }
    PostNode* pop() {
        if (!top) return nullptr;
        StackNode* tmp = top;
        PostNode* p = tmp->post;
        top = top->next;
        delete tmp; --size;
        return p;
    }
    bool isEmpty() const { return top == nullptr; }
    int getSize() const { return size; }
};

// ActionStack must delete ActionNode on pop/destructor
class ActionStack {
private:
    ActionNode* top;
    int size;
public:
    ActionStack() : top(nullptr), size(0) {}
    ~ActionStack() {
        while (top) {
            ActionNode* tmp = top;
            top = top->next;
            delete tmp;
        }
    }
    void push(const string &actionType, PostNode* post, const string &info = "") {
        ActionNode* n = new ActionNode(actionType, post, info);
        n->next = top; top = n; ++size;
    }
    // pop returns pointer and caller should delete it after processing
    ActionNode* pop() {
        if (!top) return nullptr;
        ActionNode* tmp = top;
        top = top->next;
        --size;
        tmp->next = nullptr;
        return tmp;
    }
    bool isEmpty() const { return top == nullptr; }
    int getSize() const { return size; }
};

class UserLinkedList {
private:
    UserNode* head;
    int size;
public:
    UserLinkedList() : head(nullptr), size(0) {}
    ~UserLinkedList() {
        UserNode* cur = head;
        while (cur) { UserNode* nxt = cur->next; delete cur; cur = nxt; }
    }
    void addUser(UserNode* u) {
        if (!u) return;
        u->next = head; head = u; ++size;
    }
    UserNode* findUser(const string &uname) const {
        UserNode* cur = head;
        while (cur) { if (cur->username == uname) return cur; cur = cur->next; }
        return nullptr;
    }
    bool validateUser(const string &uname, const string &pwd) const {
        UserNode* u = findUser(uname);
        return u && u->password == pwd;
    }
    void displayAllUsers() const {
        cout << "\n=== All Users ===\n";
        UserNode* cur = head;
        while (cur) { cout << "Username: " << cur->username << "\n"; cur = cur->next; }
    }
};

class FriendsLinkedList {
private:
    FriendNode* head;
    int size;
public:
    FriendsLinkedList() : head(nullptr), size(0) {}
    ~FriendsLinkedList() {
        FriendNode* cur = head;
        while (cur) { FriendNode* nxt = cur->next; delete cur; cur = nxt; }
    }
    void addFriend(const string &name) {
        if (isFriend(name)) { cout << YELLOW << name << " is already a friend.\n" << RESET; return; }
        FriendNode* n = new FriendNode(name);
        n->next = head; head = n; ++size;
        cout << GREEN << name << " added to friends list.\n" << RESET;
    }
    void removeFriend(const string &name) {
        if (!head) { cout << YELLOW << "No friends to remove.\n" << RESET; return; }
        FriendNode* cur = head; FriendNode* prev = nullptr;
        while (cur && cur->friendName != name) { prev = cur; cur = cur->next; }
        if (!cur) { cout << RED << name << " not found in friends list.\n" << RESET; return; }
        if (!prev) head = cur->next; else prev->next = cur->next;
        delete cur; --size;
        cout << GREEN << name << " removed from friends list.\n" << RESET;
    }
    bool isFriend(const string &name) const {
        FriendNode* cur = head;
        while (cur) { if (cur->friendName == name) return true; cur = cur->next; }
        return false;
    }
    void displayAllFriends() const {
        if (!head) { cout << "No friends in your list!\n"; return; }
        cout << "\n=== Your Friends ===\n";
        FriendNode* cur = head; int count = 1;
        while (cur) { cout << count++ << ". " << cur->friendName << "\n"; cur = cur->next; }
    }
    int getSize() const { return size; }
};

// ==================== SOCIAL MEDIA SYSTEM ====================

class SocialMediaSystem {
private:
    PostLinkedList allPosts;
    FeedQueue mainFeed;
    NavigationStack navHistory;
    ActionStack undoStack;
    UserLinkedList users;

    string currentUser;
    FriendsLinkedList* currentUserFriends;
    int postCounter;

    void loadSampleData() {
        users.addUser(new UserNode("admin", "admin123"));
        users.addUser(new UserNode("user1", "pass1"));
        users.addUser(new UserNode("alice", "alice123"));
        users.addUser(new UserNode("bob", "bob123"));

        PostNode* p1 = new PostNode(1, "Welcome to NexaFeed! A DSA demo.", "admin"); p1->likes = 15;
        PostNode* p2 = new PostNode(2, "Hello world! Happy coding.", "alice"); p2->likes = 8;
        PostNode* p3 = new PostNode(3, "Custom data structures in C++ are fun.", "bob"); p3->likes = 12;

        allPosts.addPost(p1); mainFeed.enqueue(p1);
        allPosts.addPost(p2); mainFeed.enqueue(p2);
        allPosts.addPost(p3); mainFeed.enqueue(p3);

        postCounter = 4;
    }

    // helper: validate logged in
    bool requireLogin() const {
        if (currentUser.empty()) {
            cout << RED << "Please login first!\n" << RESET;
            return false;
        }
        return true;
    }

public:
    SocialMediaSystem() : currentUser(""), currentUserFriends(nullptr), postCounter(1) {
        loadSampleData();
    }
    ~SocialMediaSystem() {
        if (currentUserFriends) delete currentUserFriends;
    }

    // User Management
    void createAccount() {
        printHeader("Create Account");
        string username, password;
        cout << "Enter username: ";
        getline(cin, username);
        cout << "Enter password: ";
        getline(cin, password);

        if (username.empty() || password.empty()) {
            cout << RED << "Username / password cannot be empty.\n" << RESET;
            pressEnterToContinueAndClear();
            return;
        }
        if (users.findUser(username) != nullptr) {
            cout << YELLOW << "Username already exists!\n" << RESET;
            pressEnterToContinueAndClear();
            return;
        }
        users.addUser(new UserNode(username, password));
        cout << GREEN << "Account created successfully!\n" << RESET;
        pressEnterToContinueAndClear();
    }

    bool login() {
        printHeader("Login");
        string username, password;
        cout << "Username: ";
        getline(cin, username);
        cout << "Password: ";
        getline(cin, password);

        if (users.validateUser(username, password)) {
            currentUser = username;
            if (currentUserFriends) { delete currentUserFriends; currentUserFriends = nullptr; }
            currentUserFriends = new FriendsLinkedList();

            // sample friend assignment
            if (username == "admin") { currentUserFriends->addFriend("alice"); currentUserFriends->addFriend("bob"); currentUserFriends->addFriend("user1"); }
            else if (username == "alice") { currentUserFriends->addFriend("admin"); currentUserFriends->addFriend("bob"); }
            else if (username == "bob") { currentUserFriends->addFriend("admin"); currentUserFriends->addFriend("alice"); }

            cout << GREEN << "Login successful! Welcome " << username << "!\n" << RESET;
            pressEnterToContinueAndClear(); // show message, then clear
            return true;
        } else {
            cout << RED << "Invalid username or password!\n" << RESET;
            pressEnterToContinueAndClear();
            return false;
        }
    }

    void viewProfile() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Your Profile");
        UserNode* u = users.findUser(currentUser);
        if (!u) { cout << RED << "User data not found (unexpected).\n" << RESET; pressEnterToContinueAndClear(); return; }
        cout << "Username: " << u->username << "\n";
        cout << "Profile : " << u->profileInfo << "\n";
        displayFriends();
        pressEnterToContinueAndClear();
    }

    void editProfile() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Edit Profile");
        UserNode* u = users.findUser(currentUser);
        cout << "Current profile: " << u->profileInfo << "\n";
        cout << "Enter new profile information: ";
        string newinfo;
        getline(cin, newinfo);
        if (!newinfo.empty()) { u->profileInfo = newinfo; cout << GREEN << "Profile updated.\n" << RESET; }
        else cout << YELLOW << "Profile not changed.\n" << RESET;
        pressEnterToContinueAndClear();
    }

    void addFriend() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Add Friend");
        cout << "Enter friend's username to add: ";
        string name; getline(cin, name);
        if (name == currentUser) { cout << RED << "Can't add yourself.\n" << RESET; pressEnterToContinueAndClear(); return; }
        if (!users.findUser(name)) { cout << RED << "User not found.\n" << RESET; pressEnterToContinueAndClear(); return; }
        currentUserFriends->addFriend(name);
        pressEnterToContinueAndClear();
    }

    void removeFriend() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Remove Friend");
        cout << "Enter friend's username to remove: ";
        string name; getline(cin, name);
        currentUserFriends->removeFriend(name);
        pressEnterToContinueAndClear();
    }

    void displayFriends() {
        if (!requireLogin()) { cout << YELLOW << "Please login to see friends.\n" << RESET; return; }
        currentUserFriends->displayAllFriends();
    }

    // Post Management
    void createPost() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Create Post");
        cout << "Enter content: ";
        string content; getline(cin, content);
        if (content.empty()) { cout << YELLOW << "Empty post ignored.\n" << RESET; pressEnterToContinueAndClear(); return; }
        int id = postCounter++;
        PostNode* p = new PostNode(id, content, currentUser);
        allPosts.addPost(p);
        mainFeed.enqueue(p);
        undoStack.push("CREATE", p);
        cout << GREEN << "Post created (ID: " << id << ")\n" << RESET;
        p->displayPost();
        pressEnterToContinueAndClear();
    }

    void editPost() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Edit Post");
        cout << "Enter Post ID to edit: ";
        int id = readInt();
        PostNode* p = allPosts.searchPost(id);
        if (!p) { cout << RED << "Post not found.\n" << RESET; pressEnterToContinueAndClear(); return; }
        if (p->author != currentUser) { cout << RED << "You can only edit your posts.\n" << RESET; pressEnterToContinueAndClear(); return; }
        cout << "Current content: " << p->content << "\nEnter new content: ";
        string newc; getline(cin, newc);
        if (newc.empty()) { cout << YELLOW << "Edit cancelled (empty input).\n" << RESET; pressEnterToContinueAndClear(); return; }
        string old = p->content;
        p->content = newc;
        undoStack.push("EDIT", p, old);
        cout << GREEN << "Post edited.\n" << RESET;
        pressEnterToContinueAndClear();
    }

    void deletePost() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Delete Post");
        cout << "Enter Post ID to delete: ";
        int id = readInt();
        PostNode* p = allPosts.searchPost(id);
        if (!p) { cout << RED << "Post not found.\n" << RESET; pressEnterToContinueAndClear(); return; }
        if (p->author != currentUser) { cout << RED << "You can only delete your posts.\n" << RESET; pressEnterToContinueAndClear(); return; }
        string old = p->content;
        p->content = "[DELETED] This post was deleted by the author.";
        undoStack.push("DELETE", p, old);
        cout << GREEN << "Post marked deleted (you may undo).\n" << RESET;
        pressEnterToContinueAndClear();
    }

    void likePost() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Like Post");
        cout << "Enter Post ID to like: ";
        int id = readInt();
        PostNode* p = allPosts.searchPost(id);
        if (!p) { cout << RED << "Post not found.\n" << RESET; pressEnterToContinueAndClear(); return; }
        p->likes++;
        undoStack.push("LIKE", p);
        cout << GREEN << "Post liked. Total likes: " << p->likes << "\n" << RESET;
        pressEnterToContinueAndClear();
    }

    void unlikePost() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Unlike Post");
        cout << "Enter Post ID to unlike: ";
        int id = readInt();
        PostNode* p = allPosts.searchPost(id);
        if (!p) { cout << RED << "Post not found.\n" << RESET; pressEnterToContinueAndClear(); return; }
        if (p->likes > 0) {
            p->likes--;
            undoStack.push("UNLIKE", p);
            cout << GREEN << "Post unliked. Total likes: " << p->likes << "\n" << RESET;
        } else cout << YELLOW << "No likes to remove.\n" << RESET;
        pressEnterToContinueAndClear();
    }

    void commentOnPost() {
        if (!requireLogin()) { pressEnterToContinueAndClear(); return; }
        printHeader("Comment on Post");
        cout << "Enter Post ID to comment on: ";
        int id = readInt();
        PostNode* p = allPosts.searchPost(id);
        if (!p) { cout << RED << "Post not found.\n" << RESET; pressEnterToContinueAndClear(); return; }
        cout << "Enter comment: ";
        string c; getline(cin, c);
        if (c.empty()) { cout << YELLOW << "Empty comment ignored.\n" << RESET; pressEnterToContinueAndClear(); return; }
        string full = currentUser + ": " + c;
        p->comments.push_back(full);
        undoStack.push("COMMENT", p, full);
        cout << GREEN << "Comment added.\n" << RESET;
        pressEnterToContinueAndClear();
    }

    // Feed Management
    void displayFeed() {
        printHeader("Your Feed (FIFO)");
        mainFeed.displayFeed();
        pressEnterToContinueAndClear();
    }

    void displayTrendingPosts() {
        printHeader("Trending Posts (Most Likes)");
        vector<PostNode*> v = allPosts.toVector();
        sort(v.begin(), v.end(), [](PostNode* a, PostNode* b){
            return a->likes > b->likes;
        });
        if (v.empty()) { cout << "No posts.\n"; pressEnterToContinueAndClear(); return; }
        for (auto p : v) p->displayPost();
        pressEnterToContinueAndClear();
    }

    // Navigation & Undo
    void navigateBack() {
        printHeader("Navigate Back");
        if (navHistory.isEmpty()) { cout << YELLOW << "No navigation history.\n" << RESET; pressEnterToContinueAndClear(); return; }
        PostNode* p = navHistory.pop();
        cout << GREEN << "Navigated back to post:\n" << RESET;
        if (p) p->displayPost();
        pressEnterToContinueAndClear();
    }

    void undoAction() {
        printHeader("Undo Last Action");
        if (undoStack.isEmpty()) { cout << YELLOW << "No actions to undo.\n" << RESET; pressEnterToContinueAndClear(); return; }
        ActionNode* a = undoStack.pop();
        if (!a) { pressEnterToContinueAndClear(); return; }
        cout << BLUE << "Undoing: " << a->actionType << RESET << "\n";
        if (a->actionType == "LIKE") {
            if (a->post && a->post->likes > 0) { a->post->likes--; cout << GREEN << "Like removed.\n" << RESET; }
        } else if (a->actionType == "UNLIKE") {
            if (a->post) { a->post->likes++; cout << GREEN << "Like restored.\n" << RESET; }
        } else if (a->actionType == "EDIT") {
            if (a->post) { a->post->content = a->additionalInfo; cout << GREEN << "Edit reverted.\n" << RESET; }
        } else if (a->actionType == "DELETE") {
            if (a->post) { a->post->content = a->additionalInfo; cout << GREEN << "Delete reverted.\n" << RESET; }
        } else if (a->actionType == "COMMENT") {
            if (a->post && !a->post->comments.empty()) {
                if (a->post->comments.back() == a->additionalInfo) {
                    a->post->comments.pop_back();
                    cout << GREEN << "Comment removed.\n" << RESET;
                } else {
                    // fallback remove matching comment occurrence from end
                    auto &cvec = a->post->comments;
                    for (auto it = cvec.rbegin(); it != cvec.rend(); ++it) {
                        if (*it == a->additionalInfo) {
                            cvec.erase(next(it).base());
                            cout << GREEN << "Comment removed.\n" << RESET;
                            break;
                        }
                    }
                }
            }
        } else if (a->actionType == "CREATE") {
            if (a->post) { a->post->content = "[DELETED] Created post undone."; cout << GREEN << "Created post marked deleted.\n" << RESET; }
        } else {
            cout << YELLOW << "Unknown action type.\n" << RESET;
        }
        delete a;
        pressEnterToContinueAndClear();
    }

    // Search & Sorting
    void searchPosts() {
        printHeader("Search Posts");
        cout << "Enter keyword to search: ";
        string kw; getline(cin, kw);
        if (kw.empty()) { cout << YELLOW << "Empty keyword.\n" << RESET; pressEnterToContinueAndClear(); return; }
        vector<PostNode*> v = allPosts.toVector();
        bool found = false;
        cout << BLUE << "\n=== Search Results ===\n" << RESET;
        for (auto p : v) {
            if (p->content.find(kw) != string::npos) { p->displayPost(); found = true; }
        }
        if (!found) cout << YELLOW << "No posts found for '" << kw << "'.\n" << RESET;
        pressEnterToContinueAndClear();
    }

    void sortPostsByLikes() { displayTrendingPosts(); }

    void sortPostsByDate() {
        printHeader("Posts Sorted by Date (Newest First)");
        vector<PostNode*> v = allPosts.toVector();
        sort(v.begin(), v.end(), [](PostNode* a, PostNode* b){
            return a->timestamp > b->timestamp;
        });
        for (auto p : v) p->displayPost();
        pressEnterToContinueAndClear();
    }

    // Menus
    void showMainMenu() {
        while (true) {
            clearScreen();
            printHeader("NexaFeed - Main Menu", "Lightweight Social Feed (DSA Demo)");
            cout << "1. Create Account\n2. Login\n3. Exit\n";
            cout << "Choose (1-3): ";
            int ch = readInt();
            if (ch == 1) createAccount();
            else if (ch == 2) {
                if (login()) showUserMenu();
            } else if (ch == 3) {
                cout << GREEN << "Thanks for using NexaFeed!\n" << RESET;
                pressEnterToContinueAndClear();
                break;
            } else {
                cout << RED << "Invalid choice.\n" << RESET;
                pressEnterToContinueAndClear();
            }
        }
    }

    void showUserMenu() {
        while (true) {
            clearScreen();
            printHeader("User Dashboard", "Welcome, " + currentUser);
            cout << "USER MANAGEMENT:\n";
            cout << " 1. View Profile\n 2. Edit Profile\n 3. Add Friend\n 4. Remove Friend\n 5. Display Friends\n";
            cout << "\nPOST MANAGEMENT:\n";
            cout << " 6. Create Post\n 7. Edit Post\n 8. Delete Post\n 9. Like Post\n10. Unlike Post\n11. Comment on Post\n";
            cout << "\nFEED MANAGEMENT:\n";
            cout << "12. Display Feed\n13. Display Trending\n";
            cout << "\nSEARCH & SORT:\n14. Search Posts\n15. Sort by Likes\n16. Sort by Date\n";
            cout << "\nNAVIGATION & UNDO:\n17. Navigate Back\n18. Undo Action\n19. Logout\n";
            cout << "Choose (1-19): ";
            int ch = readInt();
            switch (ch) {
                case 1: viewProfile(); break;
                case 2: editProfile(); break;
                case 3: addFriend(); break;
                case 4: removeFriend(); break;
                case 5: displayFriends(); pressEnterToContinueAndClear(); break;
                case 6: createPost(); break;
                case 7: editPost(); break;
                case 8: deletePost(); break;
                case 9: likePost(); break;
                case 10: unlikePost(); break;
                case 11: commentOnPost(); break;
                case 12: displayFeed(); break;
                case 13: displayTrendingPosts(); break;
                case 14: searchPosts(); break;
                case 15: sortPostsByLikes(); break;
                case 16: sortPostsByDate(); break;
                case 17: navigateBack(); break;
                case 18: undoAction(); break;
                case 19:
                    cout << GREEN << "Logging out...\n" << RESET;
                    if (currentUserFriends) { delete currentUserFriends; currentUserFriends = nullptr; }
                    currentUser.clear();
                    pressEnterToContinueAndClear();
                    return;
                default:
                    cout << RED << "Invalid choice.\n" << RESET;
                    pressEnterToContinueAndClear();
            }
        }
    }
};

// ==================== MAIN ====================
int main() {
    clearScreen();
    cout << BOLD << BLUE << "================================================\n" << RESET;
    cout << BOLD << GREEN << "           Welcome to NexaFeed (DSA Demo)      \n" << RESET;
    cout << BOLD << BLUE << "================================================\n" << RESET;
    cout << "Data Structures used:\n- Linked Lists (Users, Posts, Friends)\n- Queue (Feed)\n- Stacks (Navigation, Undo)\n- Sorting & Searching (for reports)\n";
    pressEnterToContinueAndClear();

    SocialMediaSystem app;
    app.showMainMenu();
    clearScreen();
    cout << "\nProject Developed for DSA Lab\n";
    return 0;
}

