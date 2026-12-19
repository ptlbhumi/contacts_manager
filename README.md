# Contacts Manager

An offline-first Contacts Manager application developed using **Flutter and Dart** as part of a Flutter Developer Take-Home Assignment.

## Features

- Fetch contacts from the DummyJSON Users API.
- Display contact name, email, phone number and profile image.
- Search contacts by name or email with debounce.
- View contact details.
- Add new contacts.
- Edit existing contacts.
- Delete contacts with confirmation.
- Local SQLite database using Drift.
- Offline contact creation and local persistence.
- Pending, synced and failed synchronization statuses.
- Automatic synchronization attempts when internet connectivity returns.
- Pull-to-refresh.
- Loading, empty and error states.
- Retry failed synchronization when the sync service runs.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | UI development |
| Dart | Programming language |
| Riverpod | State management and dependency injection |
| Drift | Local SQLite database |
| Dio | REST API communication |
| GoRouter | Navigation |
| Connectivity Plus | Network connectivity monitoring |
| Mocktail | Unit testing |

## Architecture

The application follows a layered architecture:

```text
lib/
├── core/
│   ├── database/
│   ├── network/
│   └── utils/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   └── repositories/
├── presentation/
│   └── contacts/
│       ├── screens/
│       └── widgets/
└── main.dart

test/
├── widget_test.dart
├── contact_repository_test.dart
└── contact_sync_service_test.dart
```

### Data Flow

1. The presentation layer displays contacts and handles user interactions.
2. The repository coordinates local and remote data sources.
3. The remote data source communicates with the DummyJSON API.
4. The local data source stores contact information in SQLite.
5. The sync service processes pending contact changes.

## API

**API:** https://dummyjson.com/users

The application uses the DummyJSON Users API to fetch contact information.

DummyJSON simulates create, update and delete API operations. These operations do not permanently modify the actual server database. Local SQLite remains the persistent source for the application's contact changes.

## Offline Support

- Contacts are stored locally using SQLite.
- New contacts can be created without an internet connection.
- Local changes are marked with synchronization status.
- Connectivity changes trigger synchronization attempts.
- Failed synchronization operations are marked as failed and can be retried when the sync service runs again.

## Installation and Setup

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android emulator or physical Android device

### Steps

Clone the repository:

```bash
git clone https://github.com/ptlbhumi/contacts_manager.git
```

Open the project:

```bash
cd contacts_manager
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Testing

Run all automated tests:

```bash
flutter test
```

The project includes:

- Widget test for the Contacts screen.
- Repository tests for remote loading, offline fallback and local search.
- Sync service tests for successful synchronization and failure handling.

Generate a test coverage report:

```bash
flutter test --coverage
```

## Author

**Bhumi Patel**

GitHub Repository: https://github.com/ptlbhumi/contacts_manager

---

Developed as a Flutter Developer Take-Home Assignment.