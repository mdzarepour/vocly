import 'package:isar_community/isar.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/data/model/filter.dart';
import 'package:vocly/app/data/model/word.dart';
import 'package:vocly/app/data/provider/word_helper.dart';

class WordProvider {
  final Isar _isar;

  WordProvider({required Isar isar}) : _isar = isar;

  Future<void> addWord({required Word word}) async {
    await _isar.writeTxn(() async {
      await _isar.words.put(word);
    });
  }

  Future<void> updateWord({required Word word}) async {
    await _isar.writeTxn(() async {
      await _isar.words.put(word);
    });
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

  Future<void> exportToFile({
    required String path,
    void Function(int done, int total)? onProgress,
  }) {
    return exportWordsInBackground(
      isar: _isar,
      path: path,
      onProgress: onProgress,
    );
  }

  Future<void> importFromFile({
    required String path,
    void Function(int done)? onProgress,
  }) {
    return importWordsInBackground(
      isar: _isar,
      path: path,
      onProgress: onProgress,
    );
  }
}
