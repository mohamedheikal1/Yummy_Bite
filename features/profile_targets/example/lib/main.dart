import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_strings.dart';
import 'models/ui_models.dart';
import 'screens/meal_analysis_screen.dart';
import 'screens/meal_plan_screen.dart';
import 'screens/movement_screen.dart';
import 'screens/onboarding_about_screen.dart';
import 'screens/onboarding_preferences_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/bottom_nav_bar.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

void main() => runApp(const YummyBiteApp());

/// Frontend-only UI/UX prototype shell matching the Yummy Bite design system.
/// Keeps backend, database, and calorie calculation layers untouched.
class YummyBiteApp extends StatefulWidget {
  const YummyBiteApp({super.key});

  @override
  State<YummyBiteApp> createState() => _YummyBiteAppState();
}

class _YummyBiteAppState extends State<YummyBiteApp> {
  bool _arabic = true;
  ThemeMode _themeMode = ThemeMode.light;
  bool _loggedIn = false;
  bool _showRegister = false;
  // Onboarding UI state
  bool _onboardingDone = false;
  int _onboardingStep = 0; // 0 = About you, 1 = Preferences
  double _weightKg = 72.0;
  double _heightCm = 170.0;
  int _age = 28;
  UiGender _gender = UiGender.male;
  UiGoal _goal = UiGoal.maintain;
  UiActivity _activity = UiActivity.low;
  Set<UiPreference> _preferences = {UiPreference.dairyFree};
  String _allergyText = '';

  // Main app shell UI state (mock static defaults matching screenshots)
  int _tabIndex = 0;
  int _consumedKcal = 1240;
  int _proteinG = 62;
  int _carbsG = 155;
  int _fatG = 42;
  bool _justLogged = false;
  final List<UiMeal> _loggedMeals = [MockUiData.sampleMeals.first];
  final List<UiWeightPoint> _weightPoints = [...MockUiData.initialWeightPoints];

  int get _mockDailyTarget => switch (_goal) {
    UiGoal.lose => 1650,
    UiGoal.maintain => 2000,
    UiGoal.gain => 2300,
  };

  void _toggleLocale() => setState(() => _arabic = !_arabic);

  void _toggleTheme() => setState(() {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
  });

  String _preferenceSummary(AppStrings s) {
    if (_preferences.contains(UiPreference.dairyFree)) return s.prefDairyFree;
    if (_preferences.contains(UiPreference.vegetarian)) return s.prefVegetarian;
    if (_preferences.contains(UiPreference.glutenFree)) return s.prefGlutenFree;
    return s.prefNoRestrictions;
  }

  void _openMealAnalysis(BuildContext navContext, UiMeal meal) {
    Navigator.of(navContext).push(
      MaterialPageRoute<void>(
        builder: (_) => MealAnalysisScreen(
          initialMeal: meal,
          onConfirmLog: (loggedMeal, kcal, protein, carbs, fat) {
            setState(() {
              _consumedKcal += kcal;
              _proteinG += protein;
              _carbsG += carbs;
              _fatG += fat;
              _justLogged = true;
              if (!_loggedMeals.any((m) => m.id == loggedMeal.id)) {
                _loggedMeals.insert(0, loggedMeal);
              }
              _tabIndex = 0;
            });
          },
        ),
      ),
    );
  }

  void _openSettingsSheet(BuildContext sheetContext) {
    final s = AppStrings.of(sheetContext);
    final c = sheetContext.yummy;
    showModalBottomSheet<void>(
      context: sheetContext,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.settingsTitle,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  title: Text(s.darkModeLabel),
                  secondary: Icon(
                    _themeMode == ThemeMode.dark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                  ),
                  value: _themeMode == ThemeMode.dark,
                  onChanged: (_) {
                    _toggleTheme();
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(s.languageLabel),
                  trailing: Text(
                    _arabic
                        ? 'العربية · Switch to EN'
                        : 'English · التبديل للعربية',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: c.primary,
                    ),
                  ),
                  onTap: () {
                    _toggleLocale();
                    Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _onboardingDone = false;
                      _onboardingStep = 0;
                    });
                  },
                  child: Text(s.editProfileBtn),
                ),

                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _loggedIn = false;
                      _showRegister = false;
                      _tabIndex = 0;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    shape: const StadiumBorder(),
                    foregroundColor: Theme.of(ctx).colorScheme.error,
                    side: BorderSide(color: c.border),
                  ),
                  child: Text(s.logoutBtn),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yummy Bite',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('ar'), Locale('en')],
      locale: Locale(_arabic ? 'ar' : 'en'),
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: !_loggedIn
          ? (_showRegister
                ? RegisterScreen(
                    onToggleLocale: _toggleLocale,
                    onToggleTheme: _toggleTheme,
                    onBackToLogin: () => setState(() => _showRegister = false),
                    onSubmit: (name, email, password) async {
                      await Future<void>.delayed(
                        const Duration(milliseconds: 700),
                      );
                      setState(() => _loggedIn = true);
                      return null;
                    },
                  )
                : LoginScreen(
                    onToggleLocale: _toggleLocale,
                    onToggleTheme: _toggleTheme,
                    onCreateAccount: () => setState(() => _showRegister = true),
                    onSubmit: (email, password) async {
                      await Future<void>.delayed(
                        const Duration(milliseconds: 700),
                      );
                      setState(() => _loggedIn = true);
                      return null;
                    },
                  ))
          : _onboardingDone
          ? Builder(
              builder: (navContext) {
                final s = AppStrings.of(navContext);
                return Scaffold(
                  body: IndexedStack(
                    index: _tabIndex,
                    children: [
                      TodayScreen(
                        targetKcal: _mockDailyTarget,
                        consumedKcal: _consumedKcal,
                        proteinG: _proteinG,
                        carbsG: _carbsG,
                        fatG: _fatG,
                        loggedMeals: _loggedMeals,
                        justLogged: _justLogged,
                        onOpenMealAnalysis: (meal) =>
                            _openMealAnalysis(navContext, meal),
                        onOpenSettings: () => _openSettingsSheet(navContext),
                      ),
                      MealPlanScreen(
                        targetKcal: _mockDailyTarget,
                        preferenceSummary: _preferenceSummary(s),
                        onSelectMeal: (meal) =>
                            _openMealAnalysis(navContext, meal),
                      ),
                      ProgressScreen(
                        points: _weightPoints,
                        onAddWeight: (kg) => setState(() {
                          _weightPoints.add(const UiWeightPoint('Today', 0));
                          _weightPoints[_weightPoints.length - 1] =
                              UiWeightPoint('Today', kg);
                        }),
                      ),
                      const MovementScreen(),
                    ],
                  ),
                  bottomNavigationBar: YummyBottomNavBar(
                    currentIndex: _tabIndex,
                    onSelectTab: (idx) => setState(() => _tabIndex = idx),
                    onQuickAdd: () => _openMealAnalysis(
                      navContext,
                      MockUiData.sampleMeals.first,
                    ),
                  ),
                );
              },
            )
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _onboardingStep == 0
                  ? OnboardingAboutScreen(
                      key: const ValueKey('about'),
                      initialWeight: _weightKg,
                      initialHeight: _heightCm,
                      initialAge: _age,
                      initialGender: _gender,
                      initialGoal: _goal,
                      initialActivity: _activity,
                      canGoBack: false,
                      onBack: () {},
                      onToggleLocale: _toggleLocale,
                      onToggleTheme: _toggleTheme,
                      onContinue:
                          ({
                            required weight,
                            required height,
                            required age,
                            required gender,
                            required goal,
                            required activity,
                          }) {
                            setState(() {
                              _weightKg = weight;
                              _heightCm = height;
                              _age = age;
                              _gender = gender;
                              _goal = goal;
                              _activity = activity;
                              _onboardingStep = 1;
                            });
                          },
                    )
                  : OnboardingPreferencesScreen(
                      key: const ValueKey('prefs'),
                      age: _age,
                      goal: _goal,
                      initialPreferences: _preferences,
                      initialAllergyText: _allergyText,
                      onBack: () => setState(() => _onboardingStep = 0),
                      onComplete: (prefs, allergyText) {
                        setState(() {
                          _preferences = prefs;
                          _allergyText = allergyText;
                          _onboardingDone = true;
                        });
                      },
                    ),
            ),
    );
  }
}
