import 'package:flutter/material.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:get/get.dart';
import 'package:vocly/app/modules/practice/controller/practice_controller.dart';
import 'package:vocly/app/shared/constant/vocly_color.dart';
import 'package:vocly/app/shared/widget/empty_state.dart';
import 'package:vocly/app/shared/widget/vocly_loading.dart';
import 'package:vocly/app/shared/widget/vocly_card.dart';
import 'package:vocly/app/shared/theme/vocly_typography.dart';

class PracticePage extends GetView<PracticeController> {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (controller.paginator.onScroll(notification)) {
          controller.fetchBooks();
        }
        return false;
      },
      child: const _Body(),
    );
  }
}

class _Body extends GetView<PracticeController> {
  const _Body();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final books = controller.books;
      if (controller.isLoading == LoadingStatus.init && books.isEmpty) {
        return const VoclyLoading();
      }
      return CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          const SliverToBoxAdapter(
            child: Text('Practice books', style: VoclyTypography.titleMedium),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 15)),
          if (books.isEmpty)
            const SliverFillRemaining(hasScrollBody: false, child: EmptyState())
          else
            SliverList.builder(
              itemCount: books.length,
              itemBuilder: (context, index) {
                final item = books[index];
                final book = item.book;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _BookWidget(
                    name: book.name,
                    type: book.type,
                    level: book.level,
                    wordCount: item.wordCount,
                    progress: item.wordCount == 0
                        ? 0
                        : item.learnedCount / item.wordCount,
                  ),
                );
              },
            ),
        ],
      );
    });
  }
}

class _BookWidget extends StatelessWidget {
  final String name;
  final BookType type;
  final BookLevel level;
  final int wordCount;
  final double progress;

  const _BookWidget({
    required this.name,
    required this.type,
    required this.level,
    required this.wordCount,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return VoclyCard(
      withPadding: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(name, style: VoclyTypography.titleMedium),
                const SizedBox(width: 10),
                Text('( $wordCount words )', style: VoclyTypography.bodySmall),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _TagWidget(label: type.name.capitalizeFirst ?? type.name),
                _TagWidget(label: level.name.capitalizeFirst ?? level.name),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: UiColor.backgroundColor2,
                      color: UiColor.greyBorderColor,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${(progress * 100).round()}%',
                  style: VoclyTypography.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TagWidget extends StatelessWidget {
  final String label;

  const _TagWidget({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: UiColor.newColor,
        border: Border.all(color: UiColor.greyBorderColor),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: VoclyTypography.bodySmall),
    );
  }
}
