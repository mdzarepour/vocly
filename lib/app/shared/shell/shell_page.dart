import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';
import 'package:vocly/app/modules/exam/exam_page.dart';
import 'package:vocly/app/modules/home/view/home_page.dart';
import 'package:vocly/app/modules/practice/view/practice_page.dart';
import 'package:vocly/app/shared/constant/vocly_color.dart';
import 'package:vocly/app/shared/shell/shell_controller.dart';
import 'package:vocly/app/shared/theme/vocly_typography.dart';
import 'package:vocly/app/shared/widget/vocly_card.dart';

class ShellPage extends GetView<ShellController> {
  const ShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        controller.onBackPressed();
      },
      child: Scaffold(
        drawer: const _DrawerMenu(),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            child: Center(
              child: Obx(() {
                final index = controller.selectedPageIndex;
                return IndexedStack(
                  index: index,
                  children: const [HomePage(), PracticePage(), ExamPage()],
                );
              }),
            ),
          ),
        ),
        bottomNavigationBar: _BottomNavigation(),
      ),
    );
  }
}

class _BottomNavigation extends GetView<ShellController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = controller.selectedPageIndex;
      return SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: UiColor.backgroundColor2)),
          ),
          height: 100,
          child: BottomNavigationBar(
            onTap: (index) {
              controller.changeScreen(index: index);
            },
            items: [
              BottomNavigationBarItem(
                label: "Home",
                icon: Icon(index == 0 ? Icons.home : Icons.home_outlined),
              ),
              BottomNavigationBarItem(
                label: "Practice",
                icon: Icon(index == 1 ? Icons.school : Icons.school_outlined),
              ),
              BottomNavigationBarItem(
                label: "Examp",
                icon: Icon(
                  index == 2 ? Icons.assignment : Icons.assignment_outlined,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _DrawerMenu extends GetView<ShellController> {
  const _DrawerMenu();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: UiColor.backgroundColor,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Vocly', style: VoclyTypography.displayLarge),
              const SizedBox(height: 20),
              const Divider(color: UiColor.backgroundColor2),
              const SizedBox(height: 15),
              Obx(
                () => _DrawerItem(
                  title: 'Settings',
                  icon: Icons.settings_outlined,
                  selected: controller.selectedDrawerIndex == 0,
                  onTap: () => controller.selectDrawerItem(index: 0),
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => _DrawerItem(
                  title: 'Clear storage',
                  icon: Icons.delete_outline,
                  selected: controller.selectedDrawerIndex == 2,
                  onTap: () => controller.selectDrawerItem(index: 2),
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => _DrawerItem(
                  title: 'Contact support',
                  icon: Icons.headphones_outlined,
                  selected: controller.selectedDrawerIndex == 3,
                  onTap: () => controller.selectDrawerItem(index: 3),
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => _DrawerItem(
                  title: 'See on github',
                  icon: Icons.source_outlined,
                  selected: controller.selectedDrawerIndex == 4,
                  onTap: () => controller.selectDrawerItem(index: 4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: VoclyCard(
        height: 55,
        borderColor: selected ? UiColor.errorColor : null,
        child: Row(
          children: [
            Icon(icon, color: UiColor.thirdColor),
            const SizedBox(width: 15),
            Text(
              title,
              style: VoclyTypography.titleMedium.copyWith(
                color: UiColor.thirdColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
