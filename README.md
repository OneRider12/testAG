# Dark Code App

A simple Flutter app with a dark theme and code-like font, featuring a Calendar/To-Do list and a Money Manager.

## Setup Instructions

Since the Flutter environment was not detected in the system path, the project files have been generated manually. To run the app, you need to generate the platform-specific files (Android, iOS, etc.).

1.  **Open a terminal** in this directory.
2.  Run the following command to generate the project structure:
    ```bash
    flutter create .
    ```
    *If asked to overwrite `lib/main.dart`, choose **no** (n) to keep the custom code, or let it overwrite and then restore the code.*
    *Actually, `flutter create` usually respects existing files.*

3.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

4.  **Run the app**:
    ```bash
    flutter run
    ```

## Features

1.  **Home Menu**: Select between two modes.
2.  **Calendar & To-Do**:
    - View a calendar.
    - Select a date to add/view tasks.
    - Mark tasks as completed or delete them.
3.  **Money Manager**:
    - View total balance, income, and expense.
    - Add income or expense transactions.
    - View transaction history.

## Tech Stack

-   **Flutter & Dart**
-   **Google Fonts** (Fira Code / Source Code Pro style)
-   **Table Calendar**
-   **Intl** (Date formatting)
-   **Uuid** (Unique IDs)
