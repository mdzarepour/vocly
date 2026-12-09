# Vocly

Vocly is a Flutter app for creating favorite vocabulary decks and start to learn and test your knowledge.

**Project Status:** Under development

## Screenshots

<p align="left">
<img src="https://github.com/user-attachments/assets/19506fb8-010e-46ab-a80b-3916da0a5085" width="160" alt="" />
<img src="https://github.com/user-attachments/assets/1e4df009-5a08-4429-93cb-294e6a0d58ec" width="160" alt="" />
<img src="https://github.com/user-attachments/assets/134fea83-f61c-4a69-8910-102ed4814c16" width="160" alt="" />
<img src="" width="160" alt="" />
</p>




















## What I Learned

- **Large Data Handling:** Isolates, Batch Processing, Stream Processing, and Pagination.
- **App Architecture:** Feature-Based MVC, SOLID Principles, and Layered Architecture.
- **UI Performance:** Performance Testing, Widget Optimization, and Reactive State Management.
- **Clean Code:** Testable Controllers, Separation of Concerns, and Business Logic Separation.

## Technical Decisions

- **Why Isar?** Fast local database, Query Builder, Indexes, Pagination, Lazy Loading, Watchers, and Transactions.
- **Why Feature-Based MVC?** Shared data across multiple features, clear code structure, and easier maintenance.
- **Why GetX?** MVC support, Reactive State Management, Dependency Injection, and faster development.

## Data Handling and Performance

- **Pagination:** `offset` and `limit`, with a default page size of 100 items.
- **Database Indexes:** Indexes for word name, creation date, type, and level.
- **Batch Processing:** Import and export in groups of 10,000 items.
- **Isolates:** Background database and JSON operations.
- **Stream Processing:** Reading and writing JSON data in small parts.

These methods help handle large collections, even millions of records. However, actual performance depends on the device and data size. tested on three millions words.

## Project Structure

```text
lib/
├── main.dart
└── app/
    ├── core/
    │   ├── binding/
    │   ├── enum/
    │   ├── error/
    │   ├── router/
    │   └── service/
    ├── data/
    │   ├── model/
    │   ├── provider/
    │   └── repository/
    ├── modules/
    │   ├── home/
    │   │   ├── binding/
    │   │   ├── controller/
    │   │   └── view/
    │   │       └── widget/
    │   ├── practice/
    │   └── exam/
    └── shared/
        ├── constant/
        ├── shell/
        ├── state/
        ├── theme/
        └── widget/
```

## Getting Started

### Requirements

- Flutter SDK with Dart SDK `^3.11.0`
- Required platform tools (such as Android SDK)

### Installation

```bash
git clone https://github.com/mdzarepour/vocly.git
cd vocly
flutter pub get
flutter run
```

### Run Tests

```bash
flutter analyze
flutter test
```

### Update Isar Generated Files

```bash
dart run build_runner build --delete-conflicting-outputs
```
