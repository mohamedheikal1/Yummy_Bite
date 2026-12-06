import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/profile.dart';
import '../domain/targets.dart';
import 'measurements.dart';
import 'profile_cubit.dart';

/// Provide a loaded ProfileCubit above this widget. The callback runs after
/// persistence succeeds. The host owns navigation to Today or back to Settings.
class ProfileFlow extends StatelessWidget {
  const ProfileFlow({super.key, required this.onSaved});
  final void Function(Profile profile, ProfileExperience experience) onSaved;

  @override
  Widget build(BuildContext context) => BlocBuilder<ProfileCubit, ProfileState>(
    builder: (context, state) {
      if (state.status == ProfileStatus.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (state.status == ProfileStatus.loadFailed) {
        final ar = Localizations.localeOf(context).languageCode == 'ar';
        return Center(
          child: TextButton.icon(
            onPressed: context.read<ProfileCubit>().load,
            icon: const Icon(Icons.refresh),
            label: Text(
              ar ? 'تعذّر فتح الملف. حاول تاني' : 'Cannot load profile. Retry',
            ),
          ),
        );
      }
      return _ProfileEditor(
        initial: state.profile,
        status: state.status,
        onSaved: onSaved,
      );
    },
  );
}

class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor({
    required this.initial,
    required this.status,
    required this.onSaved,
  });
  final Profile? initial;
  final ProfileStatus status;
  final void Function(Profile, ProfileExperience) onSaved;
  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  final form = GlobalKey<FormState>();
  final age = TextEditingController(),
      weight = TextEditingController(),
      height = TextEditingController(),
      restrictions = TextEditingController();
  final scroll = ScrollController();
  Set<FoodPreference> preferences = {};
  FormulaSex? sex;
  Activity? activity;
  WeightGoal? goal;
  bool imperial = false;
  bool secondStep = false;
  bool invalidCombination = false;
  bool get busy => widget.status == ProfileStatus.saving;
  int? get years => int.tryParse(normalizeDigits(age.text));
  bool get adult => (years ?? 0) >= 18 && (years ?? 0) <= 120;
  String t(String en, String ar) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    if (p == null) return;
    age.text = p.age.toString();
    restrictions.text = p.restrictions;
    preferences = {...p.preferences};
    final a = p.adult;
    if (a == null) return;
    weight.text = compactDecimal(a.weightKg);
    height.text = compactDecimal(a.heightCm);
    sex = a.sex;
    activity = a.activity;
    goal = a.goal;
  }

  @override
  void dispose() {
    for (final c in [age, weight, height, restrictions]) {
      c.dispose();
    }
    scroll.dispose();
    super.dispose();
  }

  void switchUnits(bool useImperial) {
    if (imperial == useImperial) return;
    final w = readDecimal(weight.text), h = readDecimal(height.text);
    if (w != null) {
      weight.text = compactDecimal(
        useImperial ? w / kilogramsPerPound : w * kilogramsPerPound,
      );
    }
    if (h != null) {
      height.text = compactDecimal(
        useImperial ? h / centimetersPerFoot : h * centimetersPerFoot,
      );
    }
    setState(() => imperial = useImperial);
  }

  Profile draft() => Profile(
    age: years!,
    adult: adult
        ? AdultInputs(
            weightKg:
                readDecimal(weight.text)! * (imperial ? kilogramsPerPound : 1),
            heightCm:
                readDecimal(height.text)! * (imperial ? centimetersPerFoot : 1),
            sex: sex!,
            activity: activity!,
            goal: goal!,
          )
        : null,
    preferences: preferences,
    restrictions: restrictions.text,
  );

  void goTo(bool next) {
    FocusScope.of(context).unfocus();
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() => secondStep = next);
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    if (!secondStep) {
      try {
        draft();
      } on ArgumentError {
        setState(() => invalidCombination = true);
        return;
      }
      invalidCombination = false;
      goTo(true);
      return;
    }
    final profile = draft();
    final cubit = context.read<ProfileCubit>();
    if (await cubit.save(profile) && mounted) {
      widget.onSaved(profile, cubit.state.experience!);
    }
  }

  String preferenceName(FoodPreference choice) => switch (choice) {
    FoodPreference.vegetarian => t('Vegetarian', 'نباتي'),
    FoodPreference.dairyFree => t('Dairy-free', 'بدون ألبان'),
    FoodPreference.glutenFree => t('Gluten-free', 'بدون جلوتين'),
  };

  Widget numberField(
    String key,
    String label,
    TextEditingController controller, {
    required String? Function(String?) validate,
    bool decimal = true,
    ValueChanged<String>? changed,
  }) => TextFormField(
    key: ValueKey(key),
    controller: controller,
    keyboardType: TextInputType.numberWithOptions(decimal: decimal),
    decoration: InputDecoration(labelText: label),
    validator: validate,
    onChanged: changed,
  );

  Widget select<T>(
    String key,
    String label,
    T? current,
    Map<T, String> choices,
    ValueChanged<T?> change,
  ) => DropdownButtonFormField<T>(
    key: ValueKey(key),
    initialValue: current,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final v in choices.entries)
        DropdownMenuItem(value: v.key, child: Text(v.value)),
    ],
    onChanged: (v) => setState(() => change(v)),
    validator: (v) =>
        v == null ? t('Choose an option', 'اختار من القائمة') : null,
  );

  String? measureError(String? text, double multiplier, bool isWeight) {
    final n = readDecimal(text ?? '');
    final value = (n ?? 0) * multiplier;
    final valid = isWeight
        ? AdultInputs.validWeight(value)
        : AdultInputs.validHeight(value);
    return valid
        ? null
        : t('Check the number and unit', 'راجع الرقم ووحدة القياس');
  }

  List<Widget> details() => [
    numberField(
      'age',
      t('Age in years', 'العمر بالسنوات'),
      age,
      decimal: false,
      changed: (_) => setState(() {}),
      validate: (_) {
        if ((years ?? 0) < 16 || years! > 120) {
          return t('Enter an age from 16 to 120', 'أدخل عمرًا من ١٦ إلى ١٢٠');
        }
        return null;
      },
    ),
    if (adult) ...[
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: false, label: Text(t('kg / cm', 'كجم / سم'))),
          ButtonSegment(value: true, label: Text(t('lb / ft', 'رطل / قدم'))),
        ],
        selected: {imperial},
        onSelectionChanged: (v) => switchUnits(v.single),
      ),
      numberField(
        'weight',
        imperial
            ? t('Weight (lb)', 'الوزن (رطل)')
            : t('Weight (kg)', 'الوزن (كجم)'),
        weight,
        validate: (v) =>
            measureError(v, imperial ? kilogramsPerPound : 1, true),
      ),
      numberField(
        'height',
        imperial
            ? t('Height (decimal feet)', 'الطول (قدم عشري)')
            : t('Height (cm)', 'الطول (سم)'),
        height,
        validate: (v) =>
            measureError(v, imperial ? centimetersPerFoot : 1, false),
      ),
      select(
        'sex',
        t('Sex used in the formula', 'النوع المستخدم في المعادلة'),
        sex,
        {
          FormulaSex.male: t('Male', 'ذكر'),
          FormulaSex.female: t('Female', 'أنثى'),
        },
        (v) => sex = v,
      ),
      select('goal', t('Current goal', 'هدفك الحالي'), goal, {
        WeightGoal.lose: t('Lose weight', 'خفض الوزن'),
        WeightGoal.maintain: t('Maintain weight', 'الحفاظ على الوزن'),
        WeightGoal.gain: t('Gain weight', 'زيادة الوزن'),
      }, (v) => goal = v),
      select(
        'activity',
        t('Daily activity', 'مستوى النشاط اليومي'),
        activity,
        {
          Activity.low: t('Low', 'قليل'),
          Activity.medium: t('Medium', 'متوسط'),
          Activity.high: t('High', 'مرتفع'),
        },
        (v) => activity = v,
      ),
    ] else if (years == 16 || years == 17)
      note(
        t(
          'Your profile focuses on balanced habits and food preferences.',
          'ملفك هيركّز على العادات المتوازنة وتفضيلات الأكل.',
        ),
      ),
  ];

  Widget note(String text) => Card(
    color: Theme.of(context).colorScheme.secondaryContainer,
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(16), child: Text(text)),
  );

  List<Widget> food() {
    final experience = calculateTargets(draft());
    return [
      Text(
        t('Food preferences', 'تفضيلات الأكل'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final choice in FoodPreference.values)
            FilterChip(
              label: Text(preferenceName(choice)),
              selected: preferences.contains(choice),
              onSelected: (on) => setState(() {
                if (on) {
                  preferences.add(choice);
                } else {
                  preferences.remove(choice);
                }
              }),
            ),
          FilterChip(
            label: Text(t('No preferences', 'بدون تفضيلات')),
            selected: preferences.isEmpty,
            onSelected: (_) => setState(preferences.clear),
          ),
        ],
      ),
      TextFormField(
        key: const ValueKey('restrictions'),
        controller: restrictions,
        minLines: 1,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: t(
            'Allergies or ingredients to avoid',
            'حساسية أو مكونات تتجنبها',
          ),
          helperText: t(
            'Separate entries with a comma (optional)',
            'اختياري، افصل بين المكونات بفاصلة',
          ),
        ),
      ),
      if (experience is AdultTargets) ...[
        note(
          t(
            'Estimated daily needs\n${experience.energyKcal.round()} kcal  ·  ${experience.proteinGrams.round()} g protein',
            'التقدير اليومي\n${experience.energyKcal.round()} سعرة  ·  ${experience.proteinGrams.round()} جم بروتين',
          ),
        ),
        Text(
          t(
            'For general guidance only. Always check ingredients for allergens.',
            'الأرقام إرشادية فقط. راجع المكونات للتأكد من مسببات الحساسية.',
          ),
        ),
      ] else
        note(
          t(
            'Your preferences help personalise balanced meal ideas. Always check ingredients for allergens.',
            'تفضيلاتك بتساعد في اختيار أفكار وجبات متنوعة. راجع مكونات الأكل لو عندك حساسية.',
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final widgets = [
      Row(
        children: [
          if (secondStep)
            IconButton(
              onPressed: () => goTo(false),
              icon: const BackButtonIcon(),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            ),
          Expanded(
            child: Text(
              secondStep
                  ? t('Your preferences', 'تفضيلاتك')
                  : t('About you', 'بياناتك'),
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
      LinearProgressIndicator(
        value: secondStep ? 1 : 0.5,
        borderRadius: BorderRadius.circular(8),
      ),
      Text(
        secondStep
            ? t('Familiar food, your way', 'أكل من بيئتنا، بطريقتك')
            : t('Let’s start with you', 'خلّينا نبدأ من عندك'),
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      Text(
        secondStep
            ? t(
                'Step 2 of 2 · Choose all that apply',
                'الخطوة ٢ من ٢ · اختار اللي يناسبك',
              )
            : t(
                'Step 1 of 2 · You can change these anytime',
                'الخطوة ١ من ٢ · تقدر تعدّل بياناتك في أي وقت',
              ),
      ),
      ...secondStep ? food() : details(),
      if (!secondStep && invalidCombination)
        Text(
          t(
            'Check the age, measurements and selected units together.',
            'راجع العمر والقياسات ووحداتها مع بعض.',
          ),
        ),
      if (widget.status == ProfileStatus.saveFailed)
        Text(
          t(
            'Could not save. Your entries are here. Try again.',
            'تعذّر الحفظ. بياناتك لسه موجودة، حاول تاني.',
          ),
          style: TextStyle(color: theme.colorScheme.error),
        ),
      FilledButton(
        key: const ValueKey('continue'),
        onPressed: busy ? null : submit,
        child: Text(
          busy
              ? t('Saving…', 'جارٍ الحفظ…')
              : secondStep
              ? t('Save profile', 'احفظ بياناتي')
              : t('Continue', 'متابعة'),
        ),
      ),
    ];
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 510),
          child: AbsorbPointer(
            absorbing: busy,
            child: Form(
              key: form,
              child: SingleChildScrollView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final widget in widgets)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: widget,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
