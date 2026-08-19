# Advanced Task Manager – Desktop Project

A desktop application developed with Flutter as part of the final project.

The goal is to create an advanced task management application with a clean architecture, local data persistence, sidebar navigation, light/dark theme support, and keyboard shortcuts.

## Main Features

* Project creation
* Display tasks by project
* Create tasks associated with a project
* Today's task list
* Weekly task list
* Task search
* Task deletion with confirmation
* Persistent light/dark theme
* Local data persistence using `shared_preferences`
* Desktop window configuration using `window_manager`
* Unit testing with `mockito`
* GitHub Actions workflow for testing and building

## Keyboard Shortcuts

| Shortcut   | Action                             |
| ---------- | ---------------------------------- |
| `Ctrl + N` | Create a new task                  |
| `Ctrl + F` | Show / hide the search             |
| `Ctrl + D` | Toggle between light and dark mode |

## Technologies Used

* Flutter
* Dart
* Riverpod
* Freezed
* JSON Serializable
* Shared Preferences
* Window Manager
* Mockito
* GitHub Actions

## Project Architecture

The project follows a layered architecture:

```txt
lib/
├── core/
├── domain/
│   ├── entities/
│   └── repositories/
├── applications/
│   └── providers/
├── infrastructure/
│   └── repositories/
└── presentations/
    ├── pages/
    ├── widgets/
    └── theme/
```

## Installation

Clone the repository:

```bash
git clone <repository-url>
cd Projet_Desktop_Yanice
```

Install dependencies:

```bash
flutter pub get
```

Generate the files required by Freezed:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Run the application on Windows:

```bash
flutter run -d windows
```

## Testing

Run unit tests:

```bash
flutter test
```

Analyze the project:

```bash
flutter analyze
```

## Windows Build

Create a Windows build:

```bash
flutter build windows
```

The generated build can be found in:

```txt
build/windows/x64/runner/Release/
```

## CI/CD

A GitHub Actions workflow is available at:

```txt
.github/workflows/flutter-ci.yml
```

It automatically performs the following steps:

* Install dependencies
* Generate the required files
* Analyze the project
* Run unit tests
* Build the Windows application

## Author

Project developed by **Yanice Hourcade**.

