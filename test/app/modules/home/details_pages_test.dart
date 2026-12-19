import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/core/service/dialog_service.dart';
import 'package:vocly/app/core/service/speech_service.dart';
import 'package:isar_community/isar.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/model/word.dart';
import 'package:vocly/app/data/repository/repository.dart';
import 'package:vocly/app/modules/home/controller/book_details_controller.dart';
import 'package:vocly/app/modules/home/controller/word_details_controller.dart';
import 'package:vocly/app/modules/home/view/book_details_page.dart';
import 'package:vocly/app/modules/home/view/word_details_page.dart';

void main() {
  group('Word details', () {
    test('controller loads the requested word', () async {
      final repository = _wordRepository(_word(7, 'hello'));
      final controller = WordDetailsController(
        7,
        MockDialogService(),
        MockSpeechService(),
        repository,
      );
      controller.onInit();
      addTearDown(controller.onClose);

      await Future<void>.delayed(Duration.zero);

      expect(controller.word?.name, 'hello');
      expect(controller.spellingState?.word, 'hello');
    });

    testWidgets('page displays the loaded word and key actions', (
      tester,
    ) async {
      Get.put(
        WordDetailsController(
          7,
          MockDialogService(),
          MockSpeechService(),
          _wordRepository(_word(7, 'hello')),
        ),
      );
      addTearDown(Get.reset);

      await tester.pumpWidget(const GetMaterialApp(home: WordDetailsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Listen'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete word'), findsOneWidget);
    });
  });

  group('Book details', () {
    test('controller loads the requested book', () async {
      final repository = _bookRepository(_book(4, 'favorites'));
      final controller = BookDetailsController(repository, 4);
      controller.onInit();
      addTearDown(controller.onClose);

      await Future<void>.delayed(Duration.zero);

      expect(controller.book?.name, 'favorites');
      expect(controller.words.single.name, 'hello');
    });

    testWidgets('page displays the loaded book and its words', (tester) async {
      Get.put(BookDetailsController(_bookRepository(_book(4, 'favorites')), 4));
      addTearDown(Get.reset);

      await tester.pumpWidget(const GetMaterialApp(home: BookDetailsPage()));
      await tester.pumpAndSettle();

      expect(find.text('favorites'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('hello'), findsOneWidget);
    });
  });
}

Word _word(int id, String name) => Word(
  name: name,
  meaning: 'a greeting',
  example: 'hello there',
  color: 0,
  icon: 0,
  isLearned: false,
  type: WordType.noun,
  level: WordLevel.easy,
)..id = id;

MockWordRepository _wordRepository(Word word) {
  final repository = MockWordRepository();
  when(
    () => repository.getWord(id: any(named: 'id')),
  ).thenAnswer((_) async => word);
  when(
    () => repository.watchWord(id: any(named: 'id')),
  ).thenAnswer((_) => const Stream<Word?>.empty());
  return repository;
}

Book _book(int id, String name) {
  final book = MockBook();
  final words = MockBookWords();
  when(() => words.load()).thenAnswer((_) async {});
  when(() => words.length).thenReturn(0);
  when(() => book.words).thenReturn(words);
  when(() => book.id).thenReturn(id);
  when(() => book.name).thenReturn(name);
  when(() => book.description).thenReturn('Favorite words');
  when(() => book.color).thenReturn(0);
  when(() => book.icon).thenReturn(0);
  when(() => book.type).thenReturn(BookType.general);
  return book;
}

MockBookRepository _bookRepository(Book book) {
  final repository = MockBookRepository();
  when(
    () => repository.getBook(id: any(named: 'id')),
  ).thenAnswer((_) async => book);
  when(
    () => repository.watchBook(id: any(named: 'id')),
  ).thenAnswer((_) => const Stream<Book?>.empty());
  when(
    () => repository.getBookWordsPage(
      bookId: any(named: 'bookId'),
      offset: any(named: 'offset'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) async => [_word(7, 'hello')]);
  return repository;
}

class MockWordRepository extends Mock implements WordRepository {}

class MockBookRepository extends Mock implements BookRepository {}

class MockDialogService extends Mock implements DialogService {}

class MockSpeechService extends Mock implements SpeechService {}

class MockBook extends Mock implements Book {}

// ignore: subtype_of_sealed_class
class MockBookWords extends Mock implements IsarLinks<Word> {}
