# Gym App

A **Full Stack** mobile application developed in **Flutter** for detailed strength training tracking. It allows users to log their workouts, visualize progress through interactive charts, and sync data to the cloud in real-time.

![Flutter](https://img.shields.io/badge/Flutter-3.0%2B-blue?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-orange?logo=firebase)
![Dart](https://img.shields.io/badge/Dart-3.0-blue?logo=dart)

## ✨ Key Features

* **Secure Authentication:** Login and Registration system using Firebase Auth. Data privacy is guaranteed (each user accesses only their own history).
* **Real-Time Workout Management:**
    * Create custom exercises.
    * Log sets (Weight, Reps).
    * Interactive checkboxes to mark completed sets.
    * **Auto Timer:** Automatic 60s rest timer triggers upon completing a set.
* **History & Persistence:**
    * Cloud storage with **Cloud Firestore**.
    * Complete history sorted by date.
    * Swipe-to-delete functionality for removing records.
* **Smart Reusability:** "Clone Routine" feature allows loading weights and exercises from a previous session to start training faster.
* **Progress Analysis:**
    * Interactive charts using `fl_chart`.
    * Visualization of strength records (1RM/Max Weight) over time.
    * Dynamic filters by exercise.
* **Modern UI:** Dark Mode design optimized for battery saving and gym environments.

## 🛠️ Tech Stack

* **Frontend:** Flutter (Dart).
* **Backend:** Firebase (BaaS).
    * *Authentication:* Session management.
    * *Firestore Database:* Real-time NoSQL database.
* **State Management:** `setState` + `StreamBuilder` for real-time reactivity.
* **Key Libraries:**
    * `firebase_auth` & `cloud_firestore`
    * `fl_chart` (Charts & Graphs)
    * `intl` (Date formatting)
    * `flutter_launcher_icons` (Icon customization)


## 🚀 Installation & Setup

Follow these steps to run the project locally:

1.  **Clone the repository:**
    ```bash
    git clone [https://github.com/YOUR_USERNAME/gym-tracker.git](https://github.com/YOUR_USERNAME/gym-tracker.git)
    ```

2.  **Install dependencies:**
    ```bash
    cd gym-tracker
    flutter pub get
    ```

3.  **Firebase Configuration:**
    * Create a project in the [Firebase Console](https://console.firebase.google.com/).
    * Enable **Authentication** (Email/Password) and **Firestore Database**.
    * Add your credentials in `lib/main.dart` (or use `flutterfire configure`).

4.  **Run the App:**
    ```bash
    flutter run
    ```

## 📄 Project Structure