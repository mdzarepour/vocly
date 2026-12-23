import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/repository/repository.dart';
import 'package:vocly/app/modules/practice/controller/practice_controller.dart';

void main() {
  test('refreshes after a change during an in-flight fetch', () async {
    final books = MockBookRepository();
    final words = MockWordRepository();
    final changes = StreamController<void>()..add(null);
    final firstPage = Completer<List<Book>>();
    final book = Book(
      name: 'English',
      description: 'Practice',
      color: 0,
      icon: 0,
      isLearned: false,
      type: BookType.general,
      level: BookLevel.easy,
    )..id = 1;
    int calls = 0;
    when(() => books.watchBooks()).thenAnswer((_) => Stream<void>.value(null));
    when(() => words.watchWords()).thenAnswer((_) => changes.stream);
    when(
      () => books.getBooksPage(
        offset: any(named: 'offset'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) => ++calls == 1 ? firstPage.future : Future.value([book]));
    when(
      () => books.getBookProgress(bookId: 1),
    ).thenAnswer((_) async => (total: 2, learned: 1));

    final controller = PracticeController(books, words)..onInit();
    try {
      changes.add(null);
      await Future<void>.delayed(Duration.zero);
      firstPage.complete([book]);
      await Future<void>.delayed(Duration.zero);
      expect(calls, 2);
      expect(controller.books.single.book, book);
    } finally {
      controller.onClose();
      await changes.close();
    }
  });

  test('loads books and refreshes progress when words change', () async {
    final books = MockBookRepository();
    final words = MockWordRepository();
    final changes = StreamController<void>()..add(null);
    final book = Book(
      name: 'English',
      description: 'Practice',
      color: 0,
      icon: 0,
      isLearned: false,
      type: BookType.general,
      level: BookLevel.easy,
    )..id = 1;
    int learned = 1;
    when(() => books.watchBooks()).thenAnswer((_) => Stream<void>.value(null));
    when(() => words.watchWords()).thenAnswer((_) => changes.stream);
    when(
      () => books.getBooksPage(
        offset: any(named: 'offset'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => [book]);
    when(
      () => books.getBookProgress(bookId: 1),
    ).thenAnswer((_) async => (total: 2, learned: learned));

    final controller = PracticeController(books, words)..onInit();
    try {
      await Future<void>.delayed(Duration.zero);
      expect(controller.books.single.wordCount, 2);
      expect(controller.books.single.learnedCount, 1);

      learned = 2;
      changes.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(controller.books.single.learnedCount, 2);
    } finally {
      controller.onClose();
      await changes.close();
    }
  });
}

class MockBookRepository extends Mock implements BookRepository {}

class MockWordRepository extends Mock implements WordRepository {}
