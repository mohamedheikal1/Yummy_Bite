import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/ui_models.dart';
import '../theme/app_theme.dart';

class OnboardingPreferencesScreen extends StatefulWidget {
  const OnboardingPreferencesScreen({
    super.key,
    required this.age,
    required this.goal,
    required this.initialPreferences,
    required this.initialAllergyText,
    required this.onBack,
    required this.onComplete,
  });

  final int age;
  final UiGoal goal;
  final Set<UiPreference> initialPreferences;
  final String initialAllergyText;
  final VoidCallback onBack;
  final void Function(Set<UiPreference> prefs, String allergyText) onComplete;

  @override
  State<OnboardingPreferencesScreen> createState() =>
      _OnboardingPreferencesScreenState();
}

class _OnboardingPreferencesScreenState
    extends State<OnboardingPreferencesScreen> {
  late Set<UiPreference> _prefs;
  late String _allergyText;

  @override
  void initState() {
    super.initState();
    _prefs = {...widget.initialPreferences};
    _allergyText = widget.initialAllergyText;
  }

  bool get _isAdult => widget.age >= 18;

  /// Purely static UI preview label matching the design mockups.
  String _mockKcalPreview() => switch (widget.goal) {
    UiGoal.lose => '1,650',
    UiGoal.maintain => '2,000',
    UiGoal.gain => '2,300',
  };

  String _goalSubtitle(AppStrings s) => switch (widget.goal) {
    UiGoal.lose => s.pick(
      'خسارة الوزن · تقدير قابل للتعديل',
      'Lose weight · You can adjust this',
    ),
    UiGoal.maintain => s.startingEstimateNote,
    UiGoal.gain => s.pick(
      'زيادة الوزن · تقدير قابل للتعديل',
      'Gain weight · You can adjust this',
    ),
  };

  void _togglePref(UiPreference pref) {
    setState(() {
      if (pref == UiPreference.noRestrictions) {
        _prefs = {UiPreference.noRestrictions};
      } else {
        _prefs.remove(UiPreference.noRestrictions);
        if (_prefs.contains(pref)) {
          _prefs.remove(pref);
        } else {
          _prefs.add(pref);
        }
        if (_prefs.isEmpty) {
          _prefs.add(UiPreference.noRestrictions);
        }
      }
    });
  }

  void _pickAllergies(AppStrings s) {
    final c = context.yummy;
    final customCtrl = TextEditingController(text: _allergyText);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          14,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.allergiesLabel,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            for (final (ar, en) in MockUiData.allergyPresets)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: Text(s.isArabic ? ar : en),
                onTap: () {
                  setState(() {
                    _allergyText = (ar == MockUiData.allergyPresets.first.$1)
                        ? ''
                        : (s.isArabic ? ar : en);
                  });
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
            TextField(
              controller: customCtrl,
              decoration: InputDecoration(
                hintText: s.pick('أو اكتب مكون محدد…', 'Or type an ingredient…'),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                setState(() => _allergyText = customCtrl.text.trim());
                Navigator.pop(ctx);
              },
              child: Text(s.saveBtn),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final s = AppStrings.of(context);
    final options = [
      (UiPreference.vegetarian, s.prefVegetarian),
      (UiPreference.dairyFree, s.prefDairyFree),
      (UiPreference.glutenFree, s.prefGlutenFree),
      (UiPreference.noRestrictions, s.prefNoRestrictions),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(s.prefsTitle),
      ),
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
                        Text(
                          s.prefsHeadline,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.prefsSubtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: c.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          s.foodPrefsLabel,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 3.4,
                          children: [
                            for (final (pref, label) in options)
                              _PreferencePill(
                                label: label,
                                selected: _prefs.contains(pref),
                                onTap: () => _togglePref(pref),
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          s.allergiesLabel,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _pickAllergies(s),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: c.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _allergyText.isEmpty
                                        ? s.noKnownAllergies
                                        : _allergyText,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_drop_down_rounded,
                                  color: c.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 22,
                          ),
                          decoration: BoxDecoration(
                            color: c.mintSurface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: _isAdult
                              ? Column(
                                  children: [
                                    Text(
                                      s.startingEstimateTitle,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: c.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      s.isArabic
                                          ? '${_mockKcalPreview()} سعرة'
                                          : '${_mockKcalPreview()} kcal',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _goalSubtitle(s),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Text(
                                      s.youthEstimateTitle,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: c.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      s.youthEstimateBody,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s.mifflinDisclaimer,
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
                    onPressed: () => widget.onComplete(_prefs, _allergyText),
                    child: Text(s.startMyDayBtn),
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

class _PreferencePill extends StatelessWidget {
  const _PreferencePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    return Material(
      color: selected ? c.mintSurface : c.surface,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? c.primary : c.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(Icons.check_rounded, size: 17, color: c.primary),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? c.primary : c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
