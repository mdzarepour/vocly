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
import 'package:mocktail/mocktail.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeFilter());
    registerFallbackValue(SortType.sortAtoZ);
  });
  group('Word manage', () {
    test('controller loads words and tracks selection', () async {
      final repository = _wordRepository();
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
      final repository = _wordRepository();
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
      final repository = _bookRepository();
      final controller = BookManageController(repository, DialogService());
      controller.onInit();
      addTearDown(controller.onClose);

      await controller.fetchWords();
      controller.bookSelection.select(item: controller.books.single);

      expect(controller.books.single.name, 'favorites');
      expect(controller.bookSelection.selectedIds, {2});
    });

    testWidgets('page renders loaded book and selection state', (tester) async {
      final repository = _bookRepository();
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

MockWordRepository _wordRepository() {
  final repository = MockWordRepository();
  when(
    () => repository.watchWords(),
  ).thenAnswer((_) => const Stream<void>.empty());
  when(
    () => repository.getWordsPage(
      offset: any(named: 'offset'),
      limit: any(named: 'limit'),
      filter: any(named: 'filter'),
      sort: any(named: 'sort'),
    ),
  ).thenAnswer((_) async => [_word(1, 'hello')]);
  return repository;
}

MockBookRepository _bookRepository() {
  final repository = MockBookRepository();
  when(
    () => repository.watchBooks(),
  ).thenAnswer((_) => const Stream<void>.empty());
  when(
    () => repository.getBooksPage(
      offset: any(named: 'offset'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) async => [_book(2, 'favorites')]);
  return repository;
}

class MockWordRepository extends Mock implements WordRepository {}

class MockBookRepository extends Mock implements BookRepository {}

class _FakeFilter extends Fake implements Filter {}
