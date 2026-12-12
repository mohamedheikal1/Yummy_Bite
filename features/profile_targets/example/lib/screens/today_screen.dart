import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/ui_models.dart';
import '../theme/app_theme.dart';
import '../widgets/calorie_ring.dart';
import '../widgets/food_illustration.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.userName,
    required this.targetKcal,
    required this.consumedKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.loggedMeals,
    required this.justLogged,
    required this.onOpenMealAnalysis,
    required this.onOpenSettings,
  });

  final String userName;
  final int targetKcal;
  final int consumedKcal;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final List<UiMeal> loggedMeals;
  final bool justLogged;
  final ValueChanged<UiMeal> onOpenMealAnalysis;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final s = AppStrings.of(context);
    final remaining = (targetKcal - consumedKcal).clamp(0, targetKcal);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.todayGreetingFor(userName),
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.todayDateSubtitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: onOpenSettings,
                      child: const FulBowlIllustration(
                        size: 48,
                        circular: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                YummyCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.todaysCalories,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          CalorieRing(
                            remainingKcal: remaining,
                            targetKcal: targetKcal,
                            remainingLabel: s.kcalLeft,
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_fmt(consumedKcal)} ${s.consumedLabel}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${_fmt(targetKcal)} ${s.targetLabel}',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  s.editableEstimate,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                YummyCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: MacroColumnsRow(
                    metrics: [
                      MacroMetric(
                        label: s.protein,
                        valueText: '$proteinG / 100 g',
                        color: c.macroProtein,
                        progress: proteinG / 100,
                      ),
                      MacroMetric(
                        label: s.carbs,
                        valueText: '$carbsG / 250 g',
                        color: c.macroCarbs,
                        progress: carbsG / 250,
                      ),
                      MacroMetric(
                        label: s.fat,
                        valueText: '$fatG / 67 g',
                        color: c.macroFat,
                        progress: fatG / 67,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (justLogged) ...[
                  Text(
                    s.mealLoggedHeading,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: c.mintSurface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_rounded,
                          color: c.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          s.savedSuccess,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                Text(
                  s.onYourPlateToday,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                for (final meal in loggedMeals) ...[
                  YummyCard(
                    onTap: () => onOpenMealAnalysis(meal),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        if (meal.isFeatured)
                          const FulBowlIllustration(size: 56)
                        else
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: c.mintSurface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.restaurant_rounded,
                              color: c.primary,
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
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                s.isArabic ? meal.arMeta : meal.enMeta,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: c.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                s.isArabic
                                    ? '${meal.kcal} سعرة · ${meal.proteinG} جم بروتين'
                                    : '${meal.kcal} kcal · ${meal.proteinG} g protein',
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
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _fmt(int n) {
    final str = n.toString();
    if (str.length <= 3) return str;
    return '${str.substring(0, str.length - 3)},${str.substring(str.length - 3)}';
  }
}