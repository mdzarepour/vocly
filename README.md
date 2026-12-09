# Vocly

Vocly is a Flutter app for creating and managing vocabulary collections. Users can add words to their own books and groups, search and sort words, and save or restore their vocabulary data using JSON backup files.

**Project Status:** Word and book management, search, and backup features are currently available. The Practice and Exam pages are still basic and do not have full practice or exam features yet.

## Features

- Add, edit, view, and delete words and books
- Search, filter, and sort vocabulary lists
- Load large lists page by page
- Store data locally using Isar
- Connect books and words using Isar links
- Export and import words using JSON files
- Text pronunciation using Flutter TTS
- Responsive UI with GetX

## Working with Large Data

Vocly uses different methods to handle large vocabulary collections without loading all records into memory at once.

- **Pagination:** Words and books are loaded using `offset` and `limit`. The default page size in `PaginationState` is 100 items.
- **Database Indexes:** Common word fields such as name, creation date, type, and level have indexes. This helps the database search, filter, and sort data.
- **Batch Processing:** Import and export operations process data in groups of 10,000 items to control memory usage.
- **Isolates:** JSON processing and database operations run in separate Isolates. This helps keep heavy tasks away from the main UI.
- **Stream Processing:** Export reads records in small groups and writes them to a file. Import reads the file as a stream, gets JSON objects one by one, and saves each group in a database transaction.

These methods make the app better prepared for large collections, even millions of records. However, actual performance depends on the device, storage, and data size. There is no benchmark for one million records in this project yet.

### How Import and Export Work

The main code for data transfer is in:

`lib/app/data/provider/word_helper.dart`

The process works like this:

1. The main Isar database directory and name are sent to a worker. The worker opens the database in a separate Isolate.
2. Export reads words by their IDs in small groups and writes the JSON data directly to a file.
3. Import reads the file using `openRead()` and a text decoder. The whole file is not loaded into memory as one large string or list.
4. Each group of words is saved in a database transaction. The worker also sends progress updates to the main Isolate.

**Current Limitation:** After export creates the JSON file, `PlatformService` uses `readAsBytes()` to send it to the save file window. This means the final save step may still load the whole file into memory.

For very large files, this part needs more testing on target devices. It may also need a file-based transfer method.

## Technology Choices

### Isar Community

The app stores its main data locally. It needs fast data access, search, filtering, and sorting. Isar Community was chosen for these needs.

Some useful Isar features used in this project:

- Query builder for search and pagination
- Indexes for fields used in search and sorting
- Transactions for safe batch writes
- Watchers to listen for database changes
- Links between collections, such as books and words

Database operations are kept inside providers. This helps keep database code separate from the UI.

### GetX

GetX is used for state management, dependency injection, and navigation.

It helps reduce extra code and makes it easier to update parts of the UI when data changes. For example, `Obx` can update only the widgets that depend on a specific state.

The main goal is to keep the code simple and avoid unnecessary UI updates.

### MVC-Based Structure

The project follows an MVC-based structure with some extra layers for data and services.

- **View:** Pages and widgets that show data and get user input.
- **Controller:** Manages page state and user actions. It connects the View to the Repository.
- **Model:** Main data models such as `Word` and `Book`.
- **Provider and Repository:** Handle database operations and provide data to Controllers.
- **Service:** Handles extra features such as TTS, file selection, and dialogs.

This is not a fully classic MVC structure. It uses some extra layers to keep the code organized and separate the UI from database operations.

### Widgets and UI Performance

Pages are stored inside `view` folders. Reusable widgets are stored in `shared/widget` or inside the related page folder.

Pagination helps when working with large lists. Also, `Obx` is used for specific parts of the UI, such as counters and backup progress.

This helps update only the widgets that need new data instead of rebuilding the whole page.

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

docs/
└── screenshots/

test/
```

## Data Flow

```text
User
  |
  v
View / Widget
  |
  v
GetX Controller
  |
  +--------------------> Reactive State
  |                           |
  v                           v
Repository                 Obx / View
  |
  v
Provider
  |
  v
Isar Database
  |
  v
Result / Stream
  |
  v
Controller
```

The Controller gets requests from the Repository. The Repository sends database operations to the Provider, and the Provider works with Isar.

The results and database changes are sent back to the Controller. The View then shows the updated data.

## Screenshots

You can add app screenshots to:

`docs/screenshots/`

Suggested file names:

| File | Content |
|---|---|
| `home.png` | Home page |
| `words-list.png` | Word list, filters, or sorting |
| `word-details.png` | Word details |
| `books-list.png` | Book list |
| `backup.png` | Backup or restore process |

After adding a screenshot, use this Markdown code to show it on GitHub:

```markdown
![Vocly Home Page](docs/screenshots/home.png)
```

## Getting Started

### Requirements

- Flutter SDK with a compatible Dart SDK (`sdk: ^3.11.0` in `pubspec.yaml`)
- Required platform tools for your target device (for example, Android SDK for Android)

### Installation

Clone the project and install its packages:

```bash
git clone https://github.com/mdzarepour/vocly.git
cd vocly
flutter pub get
flutter run
```

### Run Tests

To check the code and run tests:

```bash
flutter analyze
flutter test
```

### Update Isar Generated Files

Isar model files and generated files are included in the repository.

If you change the database models, run this command to update the generated files:

```bash
dart run build_runner build --delete-conflicting-outputs
```
