import 'package:isar_community/isar.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/core/service/dialog_service.dart';
import 'package:vocly/app/core/service/speech_service.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/model/filter.dart';
import 'package:vocly/app/data/model/word.dart';
import 'package:vocly/app/data/repository/repository.dart';

class MockWordRepository extends Mock implements WordRepository {}

class MockBookRepository extends Mock implements BookRepository {}

class MockDialogService extends Mock implements DialogService {}

class MockSpeechService extends Mock implements SpeechService {}

class MockBook extends Mock implements Book {}

class MockBookWords extends Mock implements IsarLinks<Word> {}

class FakeWord extends Fake implements Word {}

class FakeBook extends Fake implements Book {}

class FakeFilter extends Fake implements Filter {}

void registerMocktailFallbacks() {
  registerFallbackValue(FakeWord());
  registerFallbackValue(FakeBook());
  registerFallbackValue(FakeFilter());
  registerFallbackValue(SortType.sortAtoZ);
}
