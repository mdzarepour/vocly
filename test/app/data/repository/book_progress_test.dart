import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/model/word.dart';
import 'package:vocly/app/data/provider/book_provider.dart';
import 'package:vocly/app/data/provider/word_provider.dart';
import 'package:vocly/app/data/repository/repository.dart';

void main() {
  test('book progress counts linked words and learned words', () async {
    await Isar.initializeIsarCore(download: true);
    final directory = await Directory.systemTemp.createTemp('vocly_progress');
    final isar = await Isar.open(
      [WordSchema, BookSchema],
      directory: directory.path,
      name: 'progress_${DateTime.now().microsecondsSinceEpoch}',
      inspector: false,
    );
    try {
      final repository = Repository(
        BookProvider(isar: isar),
        WordProvider(isar: isar),
      );
      final learned = _word('hello', true);
      final remaining = _word('world', false);
      await repository.addWord(word: learned);
      await repository.addWord(word: remaining);
      final book = Book(
        name: 'English',
        description: 'Practice words',
        color: 0,
        icon: 0,
        isLearned: false,
        type: BookType.general,
        level: BookLevel.easy,
      );
      await repository.addBook(book: book, ids: [learned.id, remaining.id]);

      expect(await repository.getBookProgress(bookId: book.id), (
        total: 2,
        learned: 1,
      ));
      remaining.isLearned = true;
      await repository.updateWord(word: remaining);
      expect(await repository.getBookProgress(bookId: book.id), (
        total: 2,
        learned: 2,
      ));
    } finally {
      await isar.close(deleteFromDisk: true);
      await directory.delete(recursive: true);
    }
  });
}

Word _word(String name, bool learned) => Word(
  name: name,
  meaning: 'meaning',
  example: 'example',
  color: 0,
  icon: 0,
  isLearned: learned,
  type: WordType.noun,
  level: WordLevel.easy,
);
