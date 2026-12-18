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

void main() {
  group('Word CRUD', () {
    test('controller adds a word through the repository', () async {
      final repository = _FakeWordRepository();
      final controller = WordCrudController(
        null,
        CrudScreenType.add,
        repository,
        _FakeDialogService(),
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
      expect(repository.addedWord?.name, 'hello');
      expect(repository.addCalls, 1);
    });

    testWidgets(
      'page shows required validation and does not add an empty word',
      (tester) async {
        final repository = _FakeWordRepository();
        Get.put(
          WordCrudController(
            null,
            CrudScreenType.add,
            repository,
            _FakeDialogService(),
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
        expect(repository.addCalls, 0);
      },
    );
  });

  group('Book CRUD', () {
    test('controller adds a book through the repository', () async {
      final repository = _FakeBookRepository();
      final controller = BookCrudController(
        null,
        CrudScreenType.add,
        repository,
        _FakeDialogService(),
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
      expect(repository.addedBook?.name, 'favorites');
      expect(repository.addCalls, 1);
    });

    testWidgets(
      'page shows required validation and does not add an empty book',
      (tester) async {
        final repository = _FakeBookRepository();
        Get.put(
          BookCrudController(
            null,
            CrudScreenType.add,
            repository,
            _FakeDialogService(),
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
        expect(repository.addCalls, 0);
      },
    );
  });
}

class _FakeDialogService extends DialogService {
  @override
  Future<bool> showDialog({
    required String title,
    required String content,
    required String confirmTitle,
  }) async => true;
}

class _FakeWordRepository implements WordRepository {
  int addCalls = 0;
  Word? addedWord;

  @override
  Future<bool> isWordExist({required String name}) async => false;

  @override
  Future<void> addWord({required Word word}) async {
    addCalls++;
    addedWord = word;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBookRepository implements BookRepository {
  int addCalls = 0;
  Book? addedBook;

  @override
  Future<bool> isBookExist({required String name}) async => false;

  @override
  Future<void> addBook({required Book book, required List<int> ids}) async {
    addCalls++;
    addedBook = book;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
