import 'package:isar_community/isar.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/data/model/filter.dart';
import 'package:vocly/app/data/model/word.dart';

class WordProvider {
  static const int maximumWordCount = 100000;

  final Isar _isar;

  WordProvider({required Isar isar}) : _isar = isar;

  Future<bool> addWord({required Word word}) {
    return _putWords([word]);
  }

  Future<bool> updateWord({required Word word}) {
    return _putWords([word]);
  }

  Future<bool> isWordExist({required String name}) async {
    final result = await _isar.words.filter().nameEqualTo(name).findFirst();
    return result != null;
  }

  Future<Word?> getWord({required int id}) async {
    return await _isar.words.get(id);
  }

  Future<void> deleteWords({required List<int> ids}) async {
    await _isar.writeTxn(() async {
      await _isar.words.deleteAll(ids);
    });
  }

  Future<List<Word>> getWordsById({required List<int> ids}) async {
    final result = await _isar.words.getAll(ids);
    return result.whereType<Word>().toList();
  }

  Stream<Word?> watchWord({required int id}) {
    return _isar.words.watchObject(id);
  }

  Stream<void> watchWords() {
    return _isar.words.watchLazy(fireImmediately: true);
  }

  Stream<int> watchWordsCount() {
    return _isar.words
        .watchLazy(fireImmediately: true)
        .asyncMap((_) => _isar.words.count());
  }

  Future<List<Word>> searchWords({
    required String query,
    required int offset,
    required int limit,
  }) async {
    if (query.isEmpty) {
      return await _isar.words.where().offset(offset).limit(limit).findAll();
    }
    return await _isar.words
        .where()
        .nameStartsWith(query)
        .or()
        .meaningWordsElementStartsWith(query)
        .or()
        .exampleWordsElementStartsWith(query)
        .offset(offset)
        .limit(limit)
        .findAll();
  }

  Future<List<Word>> getWordsPage({
    required int offset,
    required int limit,
    required Filter filter,
    required SortType sort,
  }) async {
    final filtered = _isar.words
        .filter()
        .optional(filter.colors.isNotEmpty, (q) {
          return q.anyOf(
            filter.colors,
            (query, color) => query.colorEqualTo(color),
          );
        })
        .optional(filter.icons.isNotEmpty, (q) {
          return q.anyOf(
            filter.icons,
            (query, icon) => query.iconEqualTo(icon),
          );
        })
        .optional(filter.types.isNotEmpty, (q) {
          return q.anyOf(
            filter.types,
            (query, type) => query.typeEqualTo(type),
          );
        })
        .optional(filter.levels.isNotEmpty, (q) {
          return q.anyOf(
            filter.levels,
            (query, level) => query.levelEqualTo(level),
          );
        });

    final QueryBuilder<Word, Word, QAfterSortBy> sorted;
    switch (sort) {
      case SortType.sortAtoZ:
        sorted = filtered.sortByName();
        break;
      case SortType.sortZtoA:
        sorted = filtered.sortByNameDesc();
        break;
      case SortType.sortNewest:
        sorted = filtered.sortByCreateAtDesc();
        break;
      case SortType.sortOldest:
        sorted = filtered.sortByCreateAt();
        break;
    }
    return await sorted.offset(offset).limit(limit).findAll();
  }

  Future<int> countWords() {
    return _isar.words.count();
  }

  Future<List<Word>> getWordsAfterId({required int id, required int limit}) {
    return _isar.words.where().idGreaterThan(id).limit(limit).findAll();
  }

  Future<bool> addWords({required List<Word> words}) {
    return _putWords(words);
  }

  Future<bool> _putWords(List<Word> words) async {
    if (words.isEmpty) {
      return true;
    }
    return _isar.writeTxn(() async {
      final explicitIds = words
          .map((word) => word.id)
          .where((id) => id != Isar.autoIncrement)
          .toSet();
      final existingIds = (await _isar.words.getAll(
        explicitIds.toList(),
      )).whereType<Word>().map((word) => word.id).toSet();
      final autoIncrementCount = words
          .where((word) => word.id == Isar.autoIncrement)
          .length;
      final newExplicitIds = words
          .map((word) => word.id)
          .where((id) => id != Isar.autoIncrement && !existingIds.contains(id))
          .toSet();

      final newWordCount = autoIncrementCount + newExplicitIds.length;
      final currentCount = await _isar.words.count();

      if (currentCount + newWordCount > maximumWordCount) {
        return false;
      }
      await _isar.words.putAll(words);
      return true;
    });
  }
}
