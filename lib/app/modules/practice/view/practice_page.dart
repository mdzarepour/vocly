import 'package:flutter/material.dart';
import 'package:vocly/app/core/enum/enums.dart';
import 'package:get/get.dart';
import 'package:vocly/app/shared/constant/vocly_color.dart';
import 'package:vocly/app/shared/widget/vocly_card.dart';
import 'package:vocly/app/shared/theme/vocly_typography.dart';

class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  static const _books = [
    (
      name: 'Everyday English',
      type: BookType.general,
      level: BookLevel.easy,
      color: 10,
      progress: 0.65,
    ),
    (
      name: 'Short Stories',
      type: BookType.story,
      level: BookLevel.medium,
      color: 6,
      progress: 0.30,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
        const SliverToBoxAdapter(
          child: Text(
            'Select book to practice',
            style: VoclyTypography.titleLarge,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 15)),
        SliverList.builder(
          itemCount: _books.length,
          itemBuilder: (context, index) {
            final book = _books[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _BookWidget(
                name: book.name,
                type: book.type,
                level: book.level,
                color: book.color,
                progress: book.progress,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _BookWidget extends StatelessWidget {
  final String name;
  final BookType type;
  final BookLevel level;
  final int color;
  final double progress;

  const _BookWidget({
    super.key,
    required this.name,
    required this.type,
    required this.level,
    required this.color,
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
                const Text(style: VoclyTypography.bodySmall, "( 504 words )"),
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
                Text(style: VoclyTypography.bodySmall, "${progress * 100}"),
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

  const _TagWidget({super.key, required this.label});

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
