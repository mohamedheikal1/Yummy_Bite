import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/ui_models.dart';
import '../theme/app_theme.dart';

class OnboardingAboutScreen extends StatefulWidget {
  const OnboardingAboutScreen({
    super.key,
    required this.initialWeight,
    required this.initialHeight,
    required this.initialAge,
    required this.initialGender,
    required this.initialGoal,
    required this.initialActivity,
    required this.canGoBack,
    required this.onBack,
    required this.onToggleLocale,
    required this.onToggleTheme,
    required this.onContinue,
  });

  final double initialWeight;
  final double initialHeight;
  final int initialAge;
  final UiGender initialGender;
  final UiGoal initialGoal;
  final UiActivity initialActivity;
  final bool canGoBack;
  final VoidCallback onBack;
  final VoidCallback onToggleLocale;
  final VoidCallback onToggleTheme;
  final void Function({
    required double weight,
    required double height,
    required int age,
    required UiGender gender,
    required UiGoal goal,
    required UiActivity activity,
  })
  onContinue;

  @override
  State<OnboardingAboutScreen> createState() => _OnboardingAboutScreenState();
}

class _OnboardingAboutScreenState extends State<OnboardingAboutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _ageCtrl;
  late UiGender _gender;
  late UiGoal _goal;
  late UiActivity _activity;
  bool _imperial = false;

  @override
  void initState() {
    super.initState();
    _weightCtrl = TextEditingController(
      text: widget.initialWeight.toStringAsFixed(1),
    );
    _heightCtrl = TextEditingController(
      text: widget.initialHeight.toStringAsFixed(0),
    );
    _ageCtrl = TextEditingController(text: '${widget.initialAge}');
    _gender = widget.initialGender;
    _goal = widget.initialGoal;
    _activity = widget.initialActivity;
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  int get _parsedAge => int.tryParse(_ageCtrl.text.trim()) ?? 28;
  bool get _isYouth => _parsedAge == 16 || _parsedAge == 17;

  void _toggleUnits() {
    final w = double.tryParse(_weightCtrl.text.trim());
    final h = double.tryParse(_heightCtrl.text.trim());
    setState(() {
      _imperial = !_imperial;
      if (w != null) {
        _weightCtrl.text = (_imperial ? w * 2.20462 : w / 2.20462)
            .toStringAsFixed(1);
      }
      if (h != null) {
        _heightCtrl.text = (_imperial ? h / 30.48 : h * 30.48).toStringAsFixed(
          _imperial ? 1 : 0,
        );
      }
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final rawW = double.tryParse(_weightCtrl.text.trim()) ?? 72.0;
    final rawH = double.tryParse(_heightCtrl.text.trim()) ?? 170.0;
    final wKg = _imperial ? rawW / 2.20462 : rawW;
    final hCm = _imperial ? rawH * 30.48 : rawH;
    widget.onContinue(
      weight: wKg,
      height: hCm,
      age: _parsedAge,
      gender: _gender,
      goal: _goal,
      activity: _activity,
    );
  }

  void _pickActivity(AppStrings s) {
    final c = context.yummy;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                s.dailyActivityLabel,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              for (final item in UiActivity.values)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  selected: _activity == item,
                  selectedTileColor: c.mintSurface,
                  title: Text(
                    s.isArabic ? item.arLabel : item.enLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  trailing: _activity == item
                      ? Icon(Icons.check_rounded, color: c.primary)
                      : null,
                  onTap: () {
                    setState(() => _activity = item);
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
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: widget.canGoBack
            ? IconButton(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
        title: Text(s.aboutTitle),
        actions: [
          IconButton(
            tooltip: s.darkModeLabel,
            onPressed: widget.onToggleTheme,
            icon: Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 20,
            ),
          ),
          TextButton(
            onPressed: widget.onToggleLocale,
            child: Text(
              s.isArabic ? 'EN' : 'عربي',
              style: TextStyle(fontWeight: FontWeight.w700, color: c.primary),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            s.aboutHeadline,
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.aboutSubtitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: _LabeledField(
                                  label: s.weightLabel,
                                  onLabelTap: _toggleUnits,
                                  child: TextFormField(
                                    controller: _weightCtrl,
                                    enabled: !_isYouth,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    style: _inputTextStyle(c),
                                    decoration: InputDecoration(
                                      suffixText: _imperial ? 'lb' : 'kg',
                                      suffixStyle: TextStyle(
                                        color: c.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    validator: (v) {
                                      if (_isYouth) return null;
                                      final n = double.tryParse(v?.trim() ?? '');
                                      if (n == null || n <= 0) {
                                        return s.invalidNumberMsg;
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _LabeledField(
                                  label: s.heightLabel,
                                  onLabelTap: _toggleUnits,
                                  child: TextFormField(
                                    controller: _heightCtrl,
                                    enabled: !_isYouth,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    style: _inputTextStyle(c),
                                    decoration: InputDecoration(
                                      suffixText: _imperial ? 'ft' : 'cm',
                                      suffixStyle: TextStyle(
                                        color: c.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    validator: (v) {
                                      if (_isYouth) return null;
                                      final n = double.tryParse(v?.trim() ?? '');
                                      if (n == null || n <= 0) {
                                        return s.invalidNumberMsg;
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _LabeledField(
                                  label: s.ageLabel,
                                  child: TextFormField(
                                    controller: _ageCtrl,
                                    keyboardType: TextInputType.number,
                                    style: _inputTextStyle(c),
                                    onChanged: (_) => setState(() {}),
                                    validator: (v) {
                                      final age = int.tryParse(v?.trim() ?? '');
                                      if (age == null || age < 16 || age > 120) {
                                        return s.invalidAgeMsg;
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _LabeledField(
                                  label: s.genderLabel,
                                  child: DropdownButtonFormField<UiGender>(
                                    initialValue: _gender,
                                    icon: Icon(
                                      Icons.arrow_drop_down_rounded,
                                      color: c.textSecondary,
                                    ),
                                    style: _inputTextStyle(c),
                                    dropdownColor: c.surface,
                                    items: [
                                      DropdownMenuItem(
                                        value: UiGender.male,
                                        child: Text(s.male),
                                      ),
                                      DropdownMenuItem(
                                        value: UiGender.female,
                                        child: Text(s.female),
                                      ),
                                    ],
                                    onChanged: _isYouth
                                        ? null
                                        : (v) {
                                            if (v != null) {
                                              setState(() => _gender = v);
                                            }
                                          },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.formulaOnlyNote,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: _isYouth ? 0.45 : 1,
                            child: IgnorePointer(
                              ignoring: _isYouth,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    s.yourGoalLabel,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _GoalSegmentedPill(
                                    selected: _goal,
                                    onChanged: (g) => setState(() => _goal = g),
                                  ),
                                  const SizedBox(height: 14),
                                  InkWell(
                                    onTap: () => _pickActivity(s),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.surface,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: c.border.withValues(alpha: 0.8),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                s.dailyActivityLabel,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: c.textSecondary,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Icon(
                                                Icons.arrow_drop_down_rounded,
                                                size: 18,
                                                color: c.textSecondary,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            s.isArabic
                                                ? _activity.arLabel
                                                : _activity.enLabel,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: c.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            s.youthNote,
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
                      onPressed: _submit,
                      child: Text(s.continueBtn),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextStyle _inputTextStyle(YummyColors c) => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: c.textPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
    this.onLabelTap,
  });

  final String label;
  final Widget child;
  final VoidCallback? onLabelTap;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onLabelTap,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _GoalSegmentedPill extends StatelessWidget {
  const _GoalSegmentedPill({required this.selected, required this.onChanged});

  final UiGoal selected;
  final ValueChanged<UiGoal> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final s = AppStrings.of(context);
    final items = [
      (UiGoal.lose, s.goalLose),
      (UiGoal.maintain, s.goalMaintain),
      (UiGoal.gain, s.goalGain),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: c.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          for (final (goal, label) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(goal),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected == goal ? c.ctaFill : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected == goal ? c.onCtaFill : c.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
