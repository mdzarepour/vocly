import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/core/service/dialog_service.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/model/word.dart';
import 'package:vocly/app/data/repository/repository.dart';
import 'package:vocly/app/modules/home/controller/book_crud_controller.dart';
import 'package:vocly/app/modules/home/controller/word_crud_controller.dart';
import 'package:vocly/app/modules/home/view/book_crud_page.dart';
import 'package:vocly/app/modules/home/view/word_crud_page.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeWord());
    registerFallbackValue(_FakeBook());
  });
  group('Word CRUD', () {
    test('controller adds a word through the repository', () async {
      final repository = MockWordRepository();
      when(
        () => repository.isWordExist(name: any(named: 'name')),
      ).thenAnswer((_) async => false);
      when(
        () => repository.addWord(word: any(named: 'word')),
      ).thenAnswer((_) async {});
      final controller = WordCrudController(
        null,
        CrudScreenType.add,
        repository,
        MockDialogService(),
      );
      controller.onInit();
      addTearDown(controller.onClose);
      controller.nameController.text = 'hello';
      controller.meaningController.text = 'a greeting';
      controller.exampleController.text = 'hello there';

      final result = await controller.addWord();

      result.fold(
        (error) => fail(error),
        (success) => expect(success, 'Hello added'),
      );
      final capturedWord =
          verify(
                () => repository.addWord(word: captureAny(named: 'word')),
              ).captured.single
              as Word;
      expect(capturedWord.name, 'hello');
    });

    testWidgets(
      'page shows required validation and does not add an empty word',
      (tester) async {
        final repository = MockWordRepository();
        Get.put(
          WordCrudController(
            null,
            CrudScreenType.add,
            repository,
            MockDialogService(),
          ),
        );
        addTearDown(Get.reset);

        await tester.pumpWidget(const GetMaterialApp(home: WordCrudPage()));
        final addButton = find.text('Add word');
        await tester.scrollUntilVisible(
          addButton,
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(addButton);
        await tester.pump();

        final validationMessage = find.text('Please insert Name');
        await tester.scrollUntilVisible(
          validationMessage,
          -400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(validationMessage, findsOneWidget);
        verifyNever(() => repository.addWord(word: any(named: 'word')));
      },
    );
  });

  group('Book CRUD', () {
    test('controller adds a book through the repository', () async {
      final repository = MockBookRepository();
      when(
        () => repository.isBookExist(name: any(named: 'name')),
      ).thenAnswer((_) async => false);
      when(
        () => repository.addBook(
          book: any(named: 'book'),
          ids: any(named: 'ids'),
        ),
      ).thenAnswer((_) async {});
      final controller = BookCrudController(
        null,
        CrudScreenType.add,
        repository,
        MockDialogService(),
      );
      controller.onInit();
      addTearDown(controller.onClose);
      await controller.ready;
      controller.nameController.text = 'favorites';
      controller.descriptionController.text = 'Favorite words';

      final result = await controller.addWord();

      result.fold(
        (error) => fail(error),
        (success) => expect(success, 'Favorites added'),
      );
      final capturedBook =
          verify(
                () => repository.addBook(
                  book: captureAny(named: 'book'),
                  ids: captureAny(named: 'ids'),
                ),
              ).captured.first
              as Book;
      expect(capturedBook.name, 'favorites');
    });

    testWidgets(
      'page shows required validation and does not add an empty book',
      (tester) async {
        final repository = MockBookRepository();
        Get.put(
          BookCrudController(
            null,
            CrudScreenType.add,
            repository,
            MockDialogService(),
          ),
        );
        addTearDown(Get.reset);

        await tester.pumpWidget(const GetMaterialApp(home: BookCrudPage()));
        final addButton = find.text('Add book');
        await tester.scrollUntilVisible(
          addButton,
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(addButton);
        await tester.pump();

        final validationMessage = find.text('Please insert Name');
        await tester.scrollUntilVisible(
          validationMessage,
          -400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(validationMessage, findsOneWidget);
        verifyNever(
          () => repository.addBook(
            book: any(named: 'book'),
            ids: any(named: 'ids'),
          ),
        );
      },
    );
  });
}

class MockWordRepository extends Mock implements WordRepository {}

class MockBookRepository extends Mock implements BookRepository {}

class MockDialogService extends Mock implements DialogService {}

class _FakeWord extends Fake implements Word {}

class _FakeBook extends Fake implements Book {}
