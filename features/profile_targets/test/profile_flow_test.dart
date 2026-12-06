import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yummy_profile_targets/yummy_profile_targets.dart';
import 'profile_cubit_test.dart' show TestStore;

void main() {
  late TestStore store;
  late ProfileCubit cubit;
  late List<ProfileExperience> published;
  setUp(() {
    store = TestStore();
    cubit = ProfileCubit(store);
    published = [];
  });
  tearDown(() => cubit.close());
  Future<void> start(WidgetTester tester, {bool arabic = false}) async {
    await cubit.load();
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(arabic ? 'ar' : 'en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: ProfileFlow(
              onSaved: (_, experience) => published.add(experience),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String key) => find.byKey(ValueKey(key));
  Future<void> choose(WidgetTester t, String key, String value) async {
    await tap(t, field(key));
    await tap(t, find.text(value).last);
  }

  testWidgets(
    'complete two-step adult form, retain choices going back and save restrictions',
    (t) async {
      await start(t);
      await t.enterText(field('age'), '22');
      await t.pumpAndSettle();
      await t.enterText(field('weight'), '80');
      await t.enterText(field('height'), '175');
      await choose(t, 'sex', 'Male');
      await choose(t, 'goal', 'Maintain weight');
      await choose(t, 'activity', 'High');
      await tap(t, field('continue'));
      expect(find.text('Food preferences'), findsOneWidget);
      await tap(t, find.text('Dairy-free'));
      await t.enterText(field('restrictions'), 'sesame');
      await tap(t, find.byTooltip('Back'));
      expect(t.widget<TextFormField>(field('weight')).controller!.text, '80');
      await tap(t, field('continue'));
      await tap(t, field('continue'));
      expect(store.record!.restrictions, 'sesame');
      expect(store.record!.preferences, {FoodPreference.dairyFree});
      expect(published.single, isA<AdultTargets>());
    },
  );
  testWidgets(
    'age is required, below 16 is rejected, youth form skips adult fields and numeric targets',
    (t) async {
      await start(t, arabic: true);
      expect(Directionality.of(t.element(field('age'))), TextDirection.rtl);
      await tap(t, field('continue'));
      expect(find.text('أدخل عمرًا من ١٦ إلى ١٢٠'), findsOneWidget);
      await t.enterText(field('age'), '١٥');
      await tap(t, field('continue'));
      expect(published, isEmpty);
      expect(field('age'), findsOneWidget);
      await t.enterText(field('age'), '١٧');
      await t.pumpAndSettle();
      expect(field('weight'), findsNothing);
      await tap(t, field('continue'));
      expect(find.textContaining('سعرة'), findsNothing);
      await tap(t, field('continue'));
      expect(published.single, isA<BalancedHabits>());
      expect(store.record!.adult, isNull);
    },
  );
  testWidgets(
    'editing saved profile restores inputs and saves the changed activity',
    (t) async {
      store.record = Profile(
        age: 35,
        adult: const AdultInputs(
          weightKg: 70,
          heightCm: 165,
          sex: FormulaSex.female,
          activity: Activity.low,
          goal: WeightGoal.maintain,
        ),
      );
      await start(t);
      final old = cubit.state.experience as AdultTargets;
      await choose(t, 'activity', 'Medium');
      await tap(t, field('continue'));
      store.failWrite = true;
      await tap(t, field('continue'));
      expect(published, isEmpty);
      expect(find.textContaining('Could not save'), findsOneWidget);
      store.failWrite = false;
      await tap(t, field('continue'));
      expect(
        (published.single as AdultTargets).energyKcal,
        greaterThan(old.energyKcal),
      );
      expect(store.record!.adult!.activity, Activity.medium);
    },
  );
  testWidgets('incomplete adult data cannot advance or save', (t) async {
    await start(t);
    await t.enterText(field('age'), '30');
    await t.pumpAndSettle();
    await tap(t, field('continue'));
    expect(find.text('Check the number and unit'), findsWidgets);
    expect(store.writes, 0);
    expect(find.text('Your preferences'), findsNothing);
  });
}
