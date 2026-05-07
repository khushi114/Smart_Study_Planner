# Smart Study Planner

A premium, offline-first Flutter application designed to help students and professionals organize their study subjects, manage topics, schedule sessions, and track their learning progress seamlessly.

## 🌟 Features

*   **Offline-First Architecture**: Built entirely around local storage ensuring the app runs perfectly without an internet connection.
*   **Premium Material 3 UI**: Featuring carefully crafted Syne and DM Sans typography, soft indigo shadows, dynamic glassmorphic stat cards, and beautiful fluid gradients.
*   **Subject & Topic Management**: Organize courses with color-coded tags. Break down subjects into estimated-hour topics with dynamic completion tracking.
*   **Intelligent Scheduling**: Schedule dedicated study sessions with an interactive horizontal timeline view and smart duration pickers.
*   **Progress Analytics**: Custom gradient Arc and Circular Progress rings dynamically visualising overall and per-subject progress.
*   **"Jump Back In" Smart Suggestions**: Automatically identifies your lowest-progress subjects and suggests pending topics to prioritize.
*   **Advanced Searching & Filtering**: Search topics globally, toggle between list and grid views, and stack active subject & status filters simultaneously.
*   **Simulated Cloud Sync**: Automatic offline connectivity checking. Re-establishing connection triggers an animated background cloud sync.

## 🛠️ Tech Stack

*   **Flutter (SDK ^3.11.0)** - UI Toolkit
*   **Riverpod (^2.4.0)** - State Management & Dependency Injection
*   **Hive (^2.2.3)** - Blazing fast key-value local database
*   **Google Fonts** - Dynamic typography
*   **Connectivity Plus** - Network state management
*   **Intl** - Date and time formatting
*   **Uuid** - Unique identifier generation

## 🚀 Setup & Installation

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/your-username/smart_study_planner.git
    cd smart_study_planner
    ```

2.  **Fetch dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Generate Hive Adapters**:
    *(This is required to generate the `.g.dart` files for the Hive data models)*
    ```bash
    flutter pub run build_runner build --delete-conflicting-outputs
    ```

4.  **Run the app**:
    ```bash
    flutter run
    ```

## 🏗️ Architecture Overview

The app leverages a clean, Provider-based architecture:
*   `lib/models/`: Contains the Hive Object models (`Subject`, `Topic`, `StudySession`).
*   `lib/services/`: Contains `HiveService` (CRUD wrapper) and `SyncService` (Connectivity checker).
*   `lib/providers/`: Contains Riverpod `StateNotifier`s bridging the services with the UI layer (`subject_provider`, `progress_provider`, `schedule_provider`, `search_provider`).
*   `lib/screens/`: Contains the 5 core UI feature screens.
*   `lib/core/theme/`: Defines the globally accessible `AppTheme`.
