import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/core/error/vocly_error.dart';
import 'package:vocly/app/modules/home/controller/home_controller.dart';
import 'package:vocly/app/core/service/platform_service.dart';
import 'package:vocly/app/core/service/luncher_service.dart';
import 'package:vocly/app/data/repository/repository.dart';

const _pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDirectory;
  late MockWordRepository wordRepository;
  late MockBookRepository bookRepository;
  late MockPlatformService platformService;
  late HomeController controller;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('vocly_backup_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _pathProviderChannel,
          (call) async => tempDirectory.path,
        );
    wordRepository = MockWordRepository();
    bookRepository = MockBookRepository();
    platformService = MockPlatformService();
    when(
      () => wordRepository.watchWordsCount(),
    ).thenAnswer((_) => const Stream<int>.empty());
    when(
      () => bookRepository.watchBooksCount(),
    ).thenAnswer((_) => const Stream<int>.empty());
    controller = HomeController(
      MockLuncherService(),
      platformService,
      wordRepository,
      bookRepository,
    );
    controller.onInit();
  });

  tearDown(() async {
    controller.onClose();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pathProviderChannel, null);
    await tempDirectory.delete(recursive: true);
    Get.reset();
  });

  test(
    'export sends repository backup to platform service and resets state',
    () async {
      when(
        () => wordRepository.exportWordsToFile(path: any(named: 'path')),
      ).thenAnswer((_) async {});
      when(
        () => platformService.saveBackupFromPath(path: any(named: 'path')),
      ).thenAnswer((_) async => Uri.parse('file:///backup.json'));

      final result = await controller.exportWords();

      expect(result.getRight().toNullable(), 'Backup saved Successfully');
      expect(controller.loading, BackupLoading.none);
      verify(
        () => wordRepository.exportWordsToFile(path: any(named: 'path')),
      ).called(1);
      verify(
        () => platformService.saveBackupFromPath(path: any(named: 'path')),
      ).called(1);
      expect(Directory(tempDirectory.path).listSync(), isEmpty);
    },
  );

  test(
    'failed import returns repository error, clears temp, and resets state',
    () async {
      when(
        () => platformService.pickBackupFilePath(),
      ).thenAnswer((_) async => '/backup.json');
      when(
        () => wordRepository.importWordsFromFile(path: '/backup.json'),
      ).thenThrow(const AppError(errorMessage: 'Invalid backup'));
      when(() => platformService.clearImportTemp()).thenAnswer((_) async {});

      final result = await controller.importWords();

      expect(result.getLeft().toNullable(), 'Invalid backup');
      expect(controller.loading, BackupLoading.none);
      verify(() => platformService.clearImportTemp()).called(1);
    },
  );

  test(
    'rejects a second backup operation while import is in progress',
    () async {
      final importCompleter = Completer<void>();
      when(
        () => platformService.pickBackupFilePath(),
      ).thenAnswer((_) async => '/backup.json');
      when(
        () => wordRepository.importWordsFromFile(path: '/backup.json'),
      ).thenAnswer((_) => importCompleter.future);
      when(() => platformService.clearImportTemp()).thenAnswer((_) async {});

      final firstOperation = controller.importWords();
      await Future<void>.delayed(Duration.zero);
      final secondResult = await controller.exportWords();

      expect(
        secondResult.getLeft().toNullable(),
        'A backup operation is already in progress',
      );
      importCompleter.complete();
      await firstOperation;
      expect(controller.loading, BackupLoading.none);
    },
  );
}

class MockWordRepository extends Mock implements WordRepository {}

class MockBookRepository extends Mock implements BookRepository {}

class MockPlatformService extends Mock implements PlatformService {}

class MockLuncherService extends Mock implements LuncherService {}
