import 'dart:convert';
import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/core/error/vocly_error.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/model/filter.dart';
import 'package:vocly/app/data/model/word.dart';
import 'package:vocly/app/data/provider/book_provider.dart';
import 'package:vocly/app/data/provider/word_provider.dart';

abstract class BookRepository {
  Future<void> addBook({required Book book, required List<int> ids});
  Future<void> updateBook({required Book book, required List<int> ids});
  Future<bool> isBookExist({required String name});
  Future<Book?> getBook({required int id});
  Stream<Book?> watchBook({required int id});
  Stream<int> watchBooksCount();
  Stream<void> watchBooks();
  Future<List<Book>> getBooksPage({required int offset, required int limit});
  Future<({int total, int learned})> getBookProgress({required int bookId});
  Future<void> deleteBooks({required List<int> ids});
  Future<List<Word>> getBookWordsPage({
    required int bookId,
    required int offset,
    required int limit,
  });
}

abstract class WordRepository {
  Future<void> addWord({required Word word});
  Future<void> updateWord({required Word word});
  Future<bool> isWordExist({required String name});
  Future<Word?> getWord({required int id});
  Stream<Word?> watchWord({required int id});
  Stream<void> watchWords();
  Stream<int> watchWordsCount();

  Future<List<Word>> getWordsPage({
    required int offset,
    required int limit,
    required Filter filter,
    required SortType sort,
  });

  Future<List<Word>> searchWords({
    required String query,
    required int limit,
    required int offset,
  });

  Future<void> deleteWords({required List<int> ids});

  Future<void> exportWordsToFile({
    required String path,
    void Function(int done, int total)? onProgress,
  });

  Future<void> importWordsFromFile({
    required String path,
    void Function(int done)? onProgress,
  });
}

class Repository implements WordRepository, BookRepository {
  static const int _backupBatchSize = 10000;

  final WordProvider _wordProvider;
  final BookProvider _bookProvider;

  Repository(this._bookProvider, this._wordProvider);

  // ---------------- Word Operations ------------------------------------------
  static const String _wordLimitMessage =
      'Word limit is 100,000 words. Remove existing words before adding more.';

  @override
  Future<void> addWord({required Word word}) async {
    try {
      final added = await _wordProvider.addWord(word: word);
      if (!added) {
        throw const AppError(errorMessage: _wordLimitMessage);
      }
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<void> updateWord({required Word word}) async {
    try {
      final updated = await _wordProvider.updateWord(word: word);
      if (!updated) {
        throw const AppError(errorMessage: _wordLimitMessage);
      }
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<bool> isWordExist({required String name}) async {
    try {
      return await _wordProvider.isWordExist(name: name);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<Word?> getWord({required int id}) async {
    try {
      return await _wordProvider.getWord(id: id);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Stream<Word?> watchWord({required int id}) {
    try {
      return _wordProvider.watchWord(id: id);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Stream<void> watchWords() {
    try {
      return _wordProvider.watchWords();
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Stream<int> watchWordsCount() {
    try {
      return _wordProvider.watchWordsCount();
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<List<Word>> getWordsPage({
    required int offset,
    required int limit,
    required Filter filter,
    required SortType sort,
  }) async {
    try {
      return await _wordProvider.getWordsPage(
        offset: offset,
        limit: limit,
        filter: filter,
        sort: sort,
      );
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<List<Word>> searchWords({
    required String query,
    required int limit,
    required int offset,
  }) async {
    try {
      return await _wordProvider.searchWords(
        query: query,
        limit: limit,
        offset: offset,
      );
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<void> deleteWords({required List<int> ids}) async {
    try {
      const int batchSize = 10000;
      for (int i = 0; i < ids.length; i += batchSize) {
        final end = (i + batchSize < ids.length) ? i + batchSize : ids.length;
        await _wordProvider.deleteWords(ids: ids.sublist(i, end));
        await Future.delayed(Duration.zero);
      }
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  // ---------------- Backup ---------------------------------------------------

  @override
  Future<void> exportWordsToFile({
    required String path,
    void Function(int done, int total)? onProgress,
  }) async {
    try {
      final total = await _wordProvider.countWords();
      final fileWriter = File(path).openWrite(encoding: utf8);
      try {
        int exportedCount = 0;
        int lastId = Isar.minId;
        bool isFirstWord = true;
        fileWriter.write('[\n');

        while (true) {
          final words = await _wordProvider.getWordsAfterId(
            id: lastId,
            limit: _backupBatchSize,
          );
          if (words.isEmpty) {
            break;
          }
          for (final word in words) {
            if (!isFirstWord) fileWriter.write(',\n');
            fileWriter.write(jsonEncode(word.toMap()));
            isFirstWord = false;
          }
          lastId = words.last.id;
          exportedCount += words.length;
          onProgress?.call(exportedCount, total);
        }
        fileWriter.write('\n]');
        await fileWriter.flush();
      } finally {
        await fileWriter.close();
      }
    } catch (e) {
      throw AppError(errorMessage: 'Export failed: $e', cause: e);
    }
  }

  @override
  Future<void> importWordsFromFile({
    required String path,
    void Function(int done)? onProgress,
  }) async {
    try {
      final List<Word> words = [];
      final fileStream = File(
        path,
      ).openRead().transform(utf8.decoder).transform(const LineSplitter());
      await for (final line in fileStream) {
        var jsonText = line.trim();
        if (jsonText.startsWith('[')) {
          jsonText = jsonText.substring(1).trim();
        }
        if (jsonText.endsWith(',')) {
          jsonText = jsonText.substring(0, jsonText.length - 1).trim();
        }
        if (jsonText.endsWith(']')) {
          jsonText = jsonText.substring(0, jsonText.length - 1).trim();
        }
        if (jsonText.isEmpty) {
          continue;
        }
        final jsonMap = jsonDecode(jsonText) as Map<String, dynamic>;
        words.add(Word.fromMap(map: jsonMap));
        if (words.length > WordProvider.maximumWordCount) {
          throw const FormatException(
            'Backup contains more than 100,000 words.',
          );
        }
      }
      final imported = await _wordProvider.addWords(words: words);
      if (!imported) {
        throw const AppError(errorMessage: _wordLimitMessage);
      }
      onProgress?.call(words.length);
    } on AppError {
      rethrow;
    } catch (e) {
      throw AppError(errorMessage: 'Import failed: $e', cause: e);
    }
  }

  @override
  Future<void> addBook({required Book book, required List<int> ids}) async {
    try {
      final words = await _wordProvider.getWordsById(ids: ids);
      await _bookProvider.addBook(book: book, words: words);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<void> updateBook({required Book book, required List<int> ids}) async {
    try {
      final words = await _wordProvider.getWordsById(ids: ids);
      await _bookProvider.updateBook(book: book, words: words);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<bool> isBookExist({required String name}) async {
    try {
      return await _bookProvider.isBookExist(name: name);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<Book?> getBook({required int id}) async {
    try {
      return await _bookProvider.getBook(id: id);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<void> deleteBooks({required List<int> ids}) async {
    try {
      await _bookProvider.deleteBooks(ids: ids);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<List<Book>> getBooksPage({
    required int offset,
    required int limit,
  }) async {
    try {
      return await _bookProvider.getPagedBooks(offset: offset, limit: limit);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<({int total, int learned})> getBookProgress({
    required int bookId,
  }) async {
    try {
      return await _bookProvider.getBookProgress(bookId: bookId);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Stream<void> watchBooks() {
    try {
      return _bookProvider.watchBooks();
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Stream<Book?> watchBook({required int id}) {
    try {
      return _bookProvider.watchBook(id: id);
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Stream<int> watchBooksCount() {
    try {
      return _bookProvider.watchBooksCount();
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }

  @override
  Future<List<Word>> getBookWordsPage({
    required int bookId,
    required int offset,
    required int limit,
  }) async {
    try {
      return await _bookProvider.getBookWordsPage(
        bookId: bookId,
        offset: offset,
        limit: limit,
      );
    } on IsarError catch (error) {
      throw AppError(errorMessage: error.message, cause: error);
    }
  }
}
