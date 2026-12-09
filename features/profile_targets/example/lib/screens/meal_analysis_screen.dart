import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/ui_models.dart';
import '../theme/app_theme.dart';
import '../widgets/calorie_ring.dart';
import '../widgets/food_illustration.dart';

class MealAnalysisScreen extends StatefulWidget {
  const MealAnalysisScreen({
    super.key,
    required this.initialMeal,
    required this.onConfirmLog,
  });

  final UiMeal initialMeal;
  final void Function(UiMeal meal, int loggedKcal, int protein, int carbs, int fat)
  onConfirmLog;

  @override
  State<MealAnalysisScreen> createState() => _MealAnalysisScreenState();
}

class _MealAnalysisScreenState extends State<MealAnalysisScreen> {
  late final TextEditingController _searchCtrl;
  late UiMeal _meal;
  double _servings = 1.0;

  @override
  void initState() {
    super.initState();
    _meal = widget.initialMeal;
    _searchCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_searchCtrl.text.isEmpty) {
      final isAr = Localizations.localeOf(context).languageCode == 'ar';
      _searchCtrl.text = isAr ? _meal.arTitle : _meal.enTitle;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _changeServings(double delta) {
    final next = (_servings + delta).clamp(0.5, 4.0);
    setState(() => _servings = next);
  }

  void _pickQuickMeal(AppStrings s) {
    final c = context.yummy;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.searchMealHint,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              for (final m in MockUiData.sampleMeals)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(s.isArabic ? m.arTitle : m.enTitle),
                  subtitle: Text(
                    s.isArabic
                        ? '${m.kcal} سعرة · ${m.proteinG} جم بروتين'
                        : '${m.kcal} kcal · ${m.proteinG} g protein',
                  ),
                  onTap: () {
                    setState(() {
                      _meal = m;
                      _servings = 1.0;
                      _searchCtrl.text = s.isArabic ? m.arTitle : m.enTitle;
                    });
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final s = AppStrings.of(context);

    final kcal = (_meal.kcal * _servings).round();
    final protein = (_meal.proteinG * _servings).round();
    final carbs = (_meal.carbsG * _servings).round();
    final fat = (_meal.fatG * _servings).round();
    final grams = (_meal.servingGrams * _servings).round();

    final servingLabel = _servings == _servings.roundToDouble()
        ? '${_servings.round()}'
        : _servings.toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(title: Text(s.mealAnalysisTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _searchCtrl,
                          readOnly: true,
                          onTap: () => _pickQuickMeal(s),
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: c.textSecondary,
                            ),
                            hintText: s.searchMealHint,
                          ),
                        ),
                        const SizedBox(height: 14),
                        YummyCard(
                          child: Row(
                            children: [
                              if (_meal.isFeatured)
                                const FulBowlIllustration(size: 64)
                              else
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: c.mintSurface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.restaurant_rounded,
                                    color: c.primary,
                                    size: 28,
                                  ),
                                ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.isArabic
                                          ? _meal.arTitle
                                          : _meal.enTitle,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      s.isArabic ? _meal.arMeta : _meal.enMeta,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: c.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.isArabic
                                          ? '$kcal سعرة · $protein جم بروتين'
                                          : '$kcal kcal · $protein g protein',
                                      style: TextStyle(
                                        fontSize: 13,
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
                        const SizedBox(height: 12),
                        YummyCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _StepCircleButton(
                                icon: Icons.remove_rounded,
                                onTap: () => _changeServings(-0.5),
                              ),
                              Text(
                                s.isArabic
                                    ? '$servingLabel حصة · $grams جم'
                                    : '$servingLabel serving · $grams g',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                              _StepCircleButton(
                                icon: Icons.add_rounded,
                                onTap: () => _changeServings(0.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        YummyCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          child: MacroColumnsRow(
                            barOnTop: true,
                            metrics: [
                              MacroMetric(
                                label: s.protein,
                                valueText: '$protein g',
                                color: c.macroProtein,
                              ),
                              MacroMetric(
                                label: s.carbs,
                                valueText: '$carbs g',
                                color: c.macroCarbs,
                              ),
                              MacroMetric(
                                label: s.fat,
                                valueText: '$fat g',
                                color: c.macroFat,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: c.mintSurface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline_rounded,
                                color: c.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.tipTitle,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: c.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      s.isArabic
                                          ? (_meal.arTip ?? s.tipBody)
                                          : (_meal.enTip ?? s.tipBody),
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          s.mealDisclaimer,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: FilledButton(
                    onPressed: () {
                      widget.onConfirmLog(_meal, kcal, protein, carbs, fat);
                      Navigator.of(context).pop();
                    },
                    child: Text(s.confirmAndLog),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepCircleButton extends StatelessWidget {
  const _StepCircleButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    return Material(
      color: c.mintSurface,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: c.primary, size: 22),
        ),
      ),
    );
  }
}
