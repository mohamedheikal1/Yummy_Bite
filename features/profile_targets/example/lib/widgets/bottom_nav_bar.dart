import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';

/// 5-slot bottom navigation bar with soft mint active pill and center `+` FAB.
class YummyBottomNavBar extends StatelessWidget {
  const YummyBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onQuickAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final s = AppStrings.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1A221F) : c.surface,
        border: Border(top: BorderSide(color: c.border.withValues(alpha: 0.7))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 74,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: s.navToday,
                  selected: currentIndex == 0,
                  onTap: () => onSelectTab(0),
                ),
                _NavItem(
                  icon: Icons.restaurant_outlined,
                  activeIcon: Icons.restaurant_rounded,
                  label: s.navPlan,
                  selected: currentIndex == 1,
                  onTap: () => onSelectTab(1),
                ),
                _CenterAddButton(onTap: onQuickAdd),
                _NavItem(
                  icon: Icons.show_chart_rounded,
                  activeIcon: Icons.show_chart_rounded,
                  label: s.navProgress,
                  selected: currentIndex == 2,
                  onTap: () => onSelectTab(2),
                ),
                _NavItem(
                  icon: Icons.fitness_center_rounded,
                  activeIcon: Icons.fitness_center_rounded,
                  label: s.navMove,
                  selected: currentIndex == 3,
                  onTap: () => onSelectTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterAddButton extends StatelessWidget {
  const _CenterAddButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: c.primary,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            Icons.add_rounded,
            size: 26,
            color: dark ? const Color(0xFF171F1D) : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final fg = selected ? c.primary : c.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minWidth: 56, minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.mintPill : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? activeIcon : icon, size: 22, color: fg),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
