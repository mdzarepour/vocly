import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:isar_community/isar.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/model/word.dart';

const int _batchSize = 10000;

Future<void> exportWordsInBackground({
  required Isar isar,
  required String path,
  void Function(int done, int total)? onProgress,
}) async {
  final receivePort = ReceivePort();

  final subscription = receivePort.listen((message) {
    if (message is List) {
      onProgress?.call(message[0] as int, message[1] as int);
    }
  });

  try {
    final directory = isar.directory!;
    final name = isar.name;
    final sendPort = receivePort.sendPort;

    await Isolate.run(() async {
      await _exportWorker(directory, name, path, sendPort);
    });
  } finally {
    await subscription.cancel();
    receivePort.close();
  }
}

Future<void> importWordsInBackground({
  required Isar isar,
  required String path,
  void Function(int done)? onProgress,
}) async {
  final receivePort = ReceivePort();

  final subscription = receivePort.listen((message) {
    if (message is int) {
      onProgress?.call(message);
    }
  });
  try {
    final directory = isar.directory!;
    final name = isar.name;
    final sendPort = receivePort.sendPort;

    await Isolate.run(() async {
      await _importWorker(directory, name, path, sendPort);
    });
  } finally {
    await subscription.cancel();
    receivePort.close();
  }
}

Future<Isar> _openDatabase(String directory, String name) async {
  return await Isar.open(
    [WordSchema, BookSchema],
    directory: directory,
    name: name,
    inspector: false,
  );
}

Future<void> _exportWorker(
  String directory,
  String name,
  String path,
  SendPort sendPort,
) async {
  final database = await _openDatabase(directory, name);
  final fileWriter = File(path).openWrite(encoding: utf8);
  try {
    final total = database.words.countSync();
    int exportedCount = 0;
    int lastId = Isar.minId;
    bool isFirstWord = true;
    fileWriter.write('[\n');
    while (true) {
      final words = database.words
          .where()
          .idGreaterThan(lastId)
          .limit(_batchSize)
          .findAllSync();
      if (words.isEmpty) {
        break;
      }
      for (final word in words) {
        if (!isFirstWord) {
          fileWriter.write(',\n');
        }
        fileWriter.write(jsonEncode(word.toMap()));
        isFirstWord = false;
      }
      lastId = words.last.id;
      exportedCount += words.length;
      sendPort.send([exportedCount, total]);
    }
    fileWriter.write('\n]');
    await fileWriter.flush();
  } finally {
    await fileWriter.close();
    await database.close();
  }
}

Future<void> _importWorker(
  String directory,
  String name,
  String path,
  SendPort sendPort,
) async {
  final database = await _openDatabase(directory, name);

  try {
    int importedCount = 0;
    List<Word> wordsBatch = [];
    void saveBatch() {
      if (wordsBatch.isEmpty) {
        return;
      }
      database.writeTxnSync(() {
        database.words.putAllSync(wordsBatch);
      });
      importedCount += wordsBatch.length;
      sendPort.send(importedCount);
      wordsBatch = [];
    }

    final fileStream = File(path).openRead().transform(utf8.decoder);
    final jsonObjects = _readJsonObjects(fileStream);

    await for (final jsonText in jsonObjects) {
      final jsonMap = jsonDecode(jsonText) as Map<String, dynamic>;
      final word = Word.fromMap(map: jsonMap);
      wordsBatch.add(word);
      if (wordsBatch.length >= _batchSize) {
        saveBatch();
      }
    }
    saveBatch();
  } finally {
    await database.close();
  }
}

Stream<String> _readJsonObjects(Stream<String> fileStream) async* {
  String savedText = '';
  int objectDepth = 0;
  bool insideString = false;
  bool isEscaped = false;

  await for (final chunk in fileStream) {
    int objectStart = objectDepth > 0 ? 0 : -1;
    for (int i = 0; i < chunk.length; i++) {
      final char = chunk[i];
      if (objectDepth == 0) {
        if (char == '{') {
          objectDepth = 1;
          objectStart = i;
        }
        continue;
      }

      if (insideString) {
        if (isEscaped) {
          isEscaped = false;
        } else if (char == '\\') {
          isEscaped = true;
        } else if (char == '"') {
          insideString = false;
        }
      } else {
        if (char == '"') {
          insideString = true;
        } else if (char == '{') {
          objectDepth++;
        } else if (char == '}') {
          objectDepth--;
          if (objectDepth == 0) {
            savedText += chunk.substring(objectStart, i + 1);
            yield savedText;
            savedText = '';
            objectStart = -1;
          }
        }
      }
    }

    if (objectDepth > 0) {
      if (objectStart == -1) {
        savedText += chunk;
      } else {
        savedText += chunk.substring(objectStart);
      }
    }
  }
}
