import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/core/router/vocly_router.dart';
import 'package:vocly/app/core/service/luncher_service.dart';
import 'package:vocly/app/core/service/platform_service.dart';
import 'package:vocly/app/data/model/word.dart';
import 'package:vocly/app/data/repository/repository.dart';
import 'package:vocly/app/modules/home/controller/home_controller.dart';
import 'package:vocly/app/modules/home/controller/search_controller.dart';
import 'package:vocly/app/modules/home/view/home_page.dart';
import 'package:vocly/app/modules/home/view/search_page.dart';

void main() {
  testWidgets('search icon opens the search page', (tester) async {
    final words = MockWordRepository();
    final books = MockBookRepository();
    when(() => words.watchWordsCount()).thenAnswer((_) => Stream.value(0));
    when(() => books.watchBooksCount()).thenAnswer((_) => Stream.value(0));
    when(
      () => words.searchWords(
        query: any(named: 'query'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => []);
    Get.put<WordRepository>(words);
    Get.put(
      HomeController(MockLuncherService(), MockPlatformService(), words, books),
    );
    addTearDown(Get.reset);

    await tester.pumpWidget(
      GetMaterialApp(
        getPages: VoclyRouter.routes,
        home: const Scaffold(body: SingleChildScrollView(child: HomePage())),
      ),
    );
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsOneWidget);
  });

  test('search controller queries and exposes matching words', () async {
    final repository = MockWordRepository();
    final word = _word();
    when(
      () => repository.searchWords(
        query: any(named: 'query'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer(
      (invocation) async =>
          invocation.namedArguments[#query] == 'hello' ? [word] : [],
    );

    final controller = WordSearchController(repository);
    controller.onInit();
    addTearDown(Get.reset);
    await Future<void>.delayed(Duration.zero);
    controller.updateQuery(q: 'hello');
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(controller.words.single.name, 'hello');
    verify(
      () => repository.searchWords(
        query: 'hello',
        limit: any(named: 'limit'),
        offset: 0,
      ),
    ).called(1);
  });

  testWidgets('search page accepts a query and displays matching result', (
    tester,
  ) async {
    final repository = MockWordRepository();
    when(
      () => repository.searchWords(
        query: any(named: 'query'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer(
      (invocation) async =>
          invocation.namedArguments[#query] == 'hello' ? [_word()] : [],
    );
    Get.put(WordSearchController(repository));
    addTearDown(Get.reset);

    await tester.pumpWidget(const GetMaterialApp(home: SearchPage()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pumpAndSettle();

    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('home page shows current counts and main actions', (
    tester,
  ) async {
    final words = MockWordRepository();
    final books = MockBookRepository();
    when(() => words.watchWordsCount()).thenAnswer((_) => Stream.value(12));
    when(() => books.watchBooksCount()).thenAnswer((_) => Stream.value(3));
    Get.put<HomeController>(
      HomeController(MockLuncherService(), MockPlatformService(), words, books),
    );
    addTearDown(Get.reset);

    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: HomePage())),
      ),
    );

    expect(find.text('12'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Add word'), findsOneWidget);
    expect(find.text('Add book'), findsOneWidget);
    expect(find.text('Export your vocabulary'), findsOneWidget);
    expect(find.text('Import your vocabulary'), findsOneWidget);
  });
}

Word _word() => Word(
  name: 'hello',
  meaning: 'a greeting',
  example: 'hello there',
  color: 0,
  icon: 0,
  isLearned: false,
  type: WordType.noun,
  level: WordLevel.easy,
);

class MockWordRepository extends Mock implements WordRepository {}

class MockBookRepository extends Mock implements BookRepository {}

class MockPlatformService extends Mock implements PlatformService {}

class MockLuncherService extends Mock implements LuncherService {}
