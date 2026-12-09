import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/ui_models.dart';
import '../theme/app_theme.dart';
import '../widgets/food_illustration.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({
    super.key,
    required this.targetKcal,
    required this.preferenceSummary,
    required this.onSelectMeal,
  });

  final int targetKcal;
  final String preferenceSummary;
  final ValueChanged<UiMeal> onSelectMeal;

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  int _selectedDay = 0;
  bool _loading = false;
  bool _altOrder = false;

  Future<void> _regenerate() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _altOrder = !_altOrder;
    });
  }

  List<UiMeal> get _meals {
    final list = [...MockUiData.sampleMeals];
    if (_altOrder && list.length >= 3) {
      final second = list[1];
      list[1] = list[2];
      list[2] = second;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.mealPlanTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: _loading
                ? _buildSkeleton(c, s)
                : _buildPlanContent(c, s),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeleton(YummyColors c, AppStrings s) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        YummyCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.preparingPlanTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.preparingPlanSubtitle,
                      style: TextStyle(fontSize: 13, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.sync_rounded, color: c.primary, size: 22),
            ],
          ),
        ),
        const SizedBox(height: 14),
        YummyCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SkeletonBar(widthFactor: 0.72, color: c.skeleton),
              const SizedBox(height: 12),
              _SkeletonBar(widthFactor: 0.92, color: c.skeleton),
              const SizedBox(height: 12),
              _SkeletonBar(widthFactor: 0.54, color: c.skeleton),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          s.preparingPlanFooter,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, height: 1.5, color: c.textSecondary),
        ),
      ],
    );
  }

  Widget _buildPlanContent(YummyColors c, AppStrings s) {
    final meals = _meals;
    final featured = meals.first;
    final rest = meals.skip(1).toList();
    final kcalFormatted = widget.targetKcal >= 1000
        ? '${widget.targetKcal ~/ 1000},${(widget.targetKcal % 1000).toString().padLeft(3, '0')}'
        : '${widget.targetKcal}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      children: [
        SizedBox(
          height: 62,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: MockUiData.planDays.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final (ar, en) = MockUiData.planDays[index];
              final selected = index == _selectedDay;
              return GestureDetector(
                onTap: () => setState(() => _selectedDay = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 48,
                  decoration: BoxDecoration(
                    color: selected ? c.ctaFill : c.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? c.ctaFill : c.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        s.isArabic ? ar : en,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: selected ? c.onCtaFill : c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${index + 2}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: selected ? c.onCtaFill : c.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.mintSurface,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  s.isArabic
                      ? '$kcalFormatted سعرة · ${widget.preferenceSummary}'
                      : '$kcalFormatted kcal · ${widget.preferenceSummary}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: c.accentOrange,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'AI',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        YummyCard(
          onTap: () => widget.onSelectMeal(featured),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const FulBowlIllustration(size: 62),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.isArabic ? featured.arTitle : featured.enTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.isArabic ? featured.arMeta : featured.enMeta,
                      style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.isArabic
                          ? '${featured.kcal} سعرة · ${featured.proteinG} جم بروتين'
                          : '${featured.kcal} kcal · ${featured.proteinG} g protein',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final meal in rest) ...[
          YummyCard(
            onTap: () => widget.onSelectMeal(meal),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: c.mintSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.restaurant_rounded,
                    color: c.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.isArabic ? meal.arTitle : meal.enTitle,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.isArabic
                            ? '${meal.kcal} سعرة · ${meal.arMeta}'
                            : '${meal.kcal} kcal · ${meal.enMeta}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        Text(
          s.planAiNote,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, height: 1.5, color: c.textSecondary),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _regenerate,
          style: FilledButton.styleFrom(
            backgroundColor: c.mintSurface,
            foregroundColor: c.primary,
            elevation: 0,
          ),
          child: Text(s.regeneratePlan),
        ),
      ],
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.widthFactor, required this.color});
  final double widthFactor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 14,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}
