# Social Media App
[![Ask DeepWiki](https://devin.ai/assets/askdeepwiki.png)](https://deepwiki.com/Sarakhairy/social_media_app)

A feature-rich social media application built with Flutter, using Firebase for the backend and structured with Clean Architecture principles. This project showcases a scalable and maintainable approach to building complex mobile applications.

## ✨ Key Features

This application provides a complete social media experience with the following functionalities:

### 👤 Authentication & User Management
- **Sign Up & Sign In:** Secure user registration and login using Firebase Authentication.
- **Log Out:** End the current user session.
- **Account Deletion:** Users can permanently delete their accounts and associated data.

### 🏠 Home Feed
- **Dual Feeds:** A "For You" tab showing posts from all users and a "Following" tab for a personalized feed from followed users.
- **Create Posts:** Users can share their thoughts by creating new posts.
- **Interact with Posts:** Like or unlike posts and view the like count.
- **Comments:** Add new comments to posts or delete your own.
- **Post Management:** Users can delete their own posts.

### 🚶 User Profiles
- **View Profiles:** Access any user's profile to see their bio, posts, and social stats.
- **Edit Profile:** Users can update their own bio.
- **Follow System:** Follow and unfollow other users.
- **Social Stats:** View counts for posts, followers, and following.
- **Follower/Following Lists:** See detailed lists of who a user follows and who follows them.

### 🔍 Discovery & Moderation
- **User Search:** Find other users by their email.
- **Block Users:** Block any user to hide their content and prevent interaction.
- **View Blocked Users:** Manage the list of currently blocked users.
- **Report Content:** Report inappropriate posts for moderation.

### ⚙️ Settings
- **Theme Switching:** Seamlessly toggle between a custom Light and Dark mode.
- **Account Settings:** Access account management options like deletion.

## 🏗️ Architecture & Tech Stack

The application is built with a focus on scalability and separation of concerns.

- **Framework:** **Flutter** for building a native cross-platform experience from a single codebase.
- **Backend:** **Firebase**
  - **Firebase Authentication:** Handles user sign-up, login, and identity management.
  - **Cloud Firestore:** A NoSQL database for storing user data, posts, comments, likes, and follows.
- **State Management:** **Flutter BLoC (Cubit)** for managing the application's state in a predictable and testable way.
- **Architecture:** **Clean Architecture** is implemented to separate the UI (Presentation), Business Logic (Domain), and Data layers.
  - `lib/features/`: Contains feature-level modules (auth, home, profile, etc.).
  - `domain/`: Contains abstract repositories and business entities.
  - `data/`: Contains concrete implementations of repositories that interact with Firebase.
  - `presentation/`: Contains UI widgets (Pages), components, and state management (Cubits).
- **Dependency Injection:** Uses `BlocProvider` and `Provider` to make Cubits and other services available throughout the widget tree.
- **Theming:** Implements dynamic theming using the `provider` package to switch between light and dark modes.