import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/model/word.dart';
import 'package:vocly/app/data/provider/book_provider.dart';
import 'package:vocly/app/data/provider/word_provider.dart';
import 'package:vocly/app/data/repository/repository.dart';

void main() {
  late Directory directory;
  late Isar isar;
  late WordProvider wordProvider;
  late Repository repository;

  setUpAll(() => Isar.initializeIsarCore(download: true));

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('vocly_backup_repo');
    isar = await Isar.open(
      [WordSchema, BookSchema],
      directory: directory.path,
      name: 'backup_${DateTime.now().microsecondsSinceEpoch}',
      inspector: false,
    );
    wordProvider = WordProvider(isar: isar);
    repository = Repository(BookProvider(isar: isar), wordProvider);
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  test(
    'export writes the compatible JSON backup and import restores words',
    () async {
      await wordProvider.addWord(word: _word('hello', 'a greeting'));
      final backupFile = File('${directory.path}/backup.json');

      await repository.exportWordsToFile(path: backupFile.path);

      final exported = jsonDecode(await backupFile.readAsString()) as List;
      expect(exported, hasLength(1));
      expect(exported.single, {
        'name': 'hello',
        'meaning': 'a greeting',
        'example': 'hello there',
        'color': 0,
        'icon': 0,
        'isLearned': false,
        'type': WordType.noun.index,
        'level': WordLevel.easy.index,
      });

      await isar.writeTxn(() => isar.words.clear());
      await repository.importWordsFromFile(path: backupFile.path);

      final restored = await isar.words.where().findAll();
      expect(restored, hasLength(1));
      expect(restored.single.name, 'hello');
      expect(restored.single.meaning, 'a greeting');
      expect(restored.single.example, 'hello there');
      expect(restored.single.type, WordType.noun);
      expect(restored.single.level, WordLevel.easy);
    },
  );

  test('invalid backup fails without changing existing records', () async {
    await wordProvider.addWord(word: _word('keep', 'existing data'));
    final backupFile = File('${directory.path}/invalid.json');
    await backupFile.writeAsString('[\n{"name":"broken"}\n]');

    await expectLater(
      repository.importWordsFromFile(path: backupFile.path),
      throwsA(isA<Exception>()),
    );

    final words = await isar.words.where().findAll();
    expect(words, hasLength(1));
    expect(words.single.name, 'keep');
  });
}

Word _word(String name, String meaning) => Word(
  name: name,
  meaning: meaning,
  example: 'hello there',
  color: 0,
  icon: 0,
  isLearned: false,
  type: WordType.noun,
  level: WordLevel.easy,
);
