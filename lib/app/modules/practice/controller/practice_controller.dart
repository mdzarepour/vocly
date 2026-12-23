import 'dart:async';

import 'package:get/get.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:vocly/app/data/model/book.dart';
import 'package:vocly/app/data/repository/repository.dart';
import 'package:vocly/app/shared/state/pagination_state.dart';

typedef PracticeBook = ({Book book, int wordCount, int learnedCount});

class PracticeController extends GetxController {
  final BookRepository _bookRepository;
  final WordRepository _wordRepository;

  PracticeController(this._bookRepository, this._wordRepository);

  late final StreamSubscription<void> _bookSubscription;
  late final StreamSubscription<void> _wordSubscription;
  late final PaginationState paginator;

  final RxList<PracticeBook> _books = <PracticeBook>[].obs;
  List<PracticeBook> get books => _books;

  final Rx<LoadingStatus> _loading = Rx(LoadingStatus.init);
  LoadingStatus get isLoading => _loading.value;

  int _generation = 0;

  Future<void> fetchBooks() async {
    if (_loading.value == LoadingStatus.working) return;

    final generation = _generation;
    if (_loading.value != LoadingStatus.init) {
      _loading.value = LoadingStatus.working;
    }
    try {
      await paginator.fetchNextPage<PracticeBook>(
        listLength: _books.length,
        fetcher: (limit, offset) async {
          final books = await _bookRepository.getBooksPage(
            offset: offset,
            limit: limit,
          );
          final List<PracticeBook> results = [];
          for (final book in books) {
            final progress = await _bookRepository.getBookProgress(
              bookId: book.id,
            );
            results.add((
              book: book,
              wordCount: progress.total,
              learnedCount: progress.learned,
            ));
          }
          return results;
        },
        onSuccess: (books) {
          if (generation == _generation && !isClosed) _books.addAll(books);
        },
      );
    } finally {
      if (generation == _generation) _loading.value = LoadingStatus.none;
    }
  }

  Future<void> refreshPage() {
    if (isClosed) return Future.value();
    _generation++;
    _books.clear();
    paginator.reset();
    _loading.value = LoadingStatus.none;
    return fetchBooks();
  }

  @override
  void onInit() {
    paginator = PaginationState();
    _bookSubscription = _bookRepository.watchBooks().skip(1).listen((_) {
      refreshPage();
    });
    _wordSubscription = _wordRepository.watchWords().skip(1).listen((_) {
      refreshPage();
    });
    fetchBooks();
    super.onInit();
  }

  @override
  void onClose() {
    _bookSubscription.cancel();
    _wordSubscription.cancel();
    super.onClose();
  }
}
