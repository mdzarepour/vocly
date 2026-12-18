import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/core/service/dialog_service.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/model/filter.dart';
import 'package:vocly/app/data/model/word.dart';
import 'package:vocly/app/data/repository/repository.dart';
import 'package:vocly/app/modules/home/controller/book_manage_controller.dart';
import 'package:vocly/app/modules/home/controller/word_manage_controller.dart';
import 'package:vocly/app/modules/home/view/book_manage_page.dart';
import 'package:vocly/app/modules/home/view/word_manage_page.dart';

void main() {
  group('Word manage', () {
    test('controller loads words and tracks selection', () async {
      final repository = _FakeWordRepository([_word(1, 'hello')]);
      final controller = WordManageController(
        WordManagerScreenType.selectWords,
        repository,
        DialogService(),
      );
      controller.onInit();
      addTearDown(controller.onClose);

      await controller.fetchWords();
      controller.wordSelection.select(item: controller.words.single);

      expect(controller.words.single.name, 'hello');
      expect(controller.wordSelection.selectedIds, {1});
    });

    testWidgets('page renders loaded word and selection state', (tester) async {
      final repository = _FakeWordRepository([_word(1, 'hello')]);
      final controller = Get.put(
        WordManageController(
          WordManagerScreenType.selectWords,
          repository,
          DialogService(),
        ),
      );
      await controller.fetchWords();
      addTearDown(Get.reset);

      await tester.pumpWidget(const GetMaterialApp(home: WordManagePage()));
      await tester.pumpAndSettle();

      expect(find.text('hello'), findsOneWidget);
      await tester.longPress(find.text('hello'));
      await tester.pump();
      expect(find.text('1 selected'), findsOneWidget);
    });
  });

  group('Book manage', () {
    test('controller loads books and tracks selection', () async {
      final repository = _FakeBookRepository([_book(2, 'favorites')]);
      final controller = BookManageController(repository, DialogService());
      controller.onInit();
      addTearDown(controller.onClose);

      await controller.fetchWords();
      controller.bookSelection.select(item: controller.books.single);

      expect(controller.books.single.name, 'favorites');
      expect(controller.bookSelection.selectedIds, {2});
    });

    testWidgets('page renders loaded book and selection state', (tester) async {
      final repository = _FakeBookRepository([_book(2, 'favorites')]);
      final controller = Get.put(
        BookManageController(repository, DialogService()),
      );
      await controller.fetchWords();
      addTearDown(Get.reset);

      await tester.pumpWidget(const GetMaterialApp(home: BookManagePage()));
      await tester.pumpAndSettle();

      expect(find.text('favorites'), findsOneWidget);
      await tester.longPress(find.text('favorites'));
      await tester.pump();
      expect(find.text('1 selected'), findsOneWidget);
    });
  });
}

Word _word(int id, String name) => Word(
  name: name,
  meaning: 'meaning',
  example: 'example',
  color: 0,
  icon: 0,
  isLearned: false,
  type: WordType.noun,
  level: WordLevel.easy,
)..id = id;

Book _book(int id, String name) => Book(
  name: name,
  description: 'description',
  color: 0,
  icon: 0,
  isLearned: false,
  type: BookType.general,
  level: BookLevel.easy,
)..id = id;

class _FakeWordRepository implements WordRepository {
  final List<Word> words;
  _FakeWordRepository(this.words);

  @override
  Stream<void> watchWords() => const Stream<void>.empty();

  @override
  Future<List<Word>> getWordsPage({
    required int offset,
    required int limit,
    required Filter filter,
    required SortType sort,
  }) async => words.skip(offset).take(limit).toList();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBookRepository implements BookRepository {
  final List<Book> books;
  _FakeBookRepository(this.books);

  @override
  Stream<void> watchBooks() => const Stream<void>.empty();

  @override
  Future<List<Book>> getBooksPage({
    required int offset,
    required int limit,
  }) async => books.skip(offset).take(limit).toList();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
