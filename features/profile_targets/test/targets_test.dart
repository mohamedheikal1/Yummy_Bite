import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:yummy_profile_targets/yummy_profile_targets.dart';
import 'package:yummy_profile_targets/src/presentation/measurements.dart';

Profile fixture({
  int age = 22,
  double kg = 80,
  double cm = 175,
  FormulaSex sex = FormulaSex.male,
  Activity activity = Activity.high,
  WeightGoal goal = WeightGoal.lose,
}) => Profile(
  age: age,
  adult: AdultInputs(
    weightKg: kg,
    heightCm: cm,
    sex: sex,
    activity: activity,
    goal: goal,
  ),
);

void main() {
  test(
    'matches the adult example in section 3.4 before and after display rounding',
    () {
      final result = calculateTargets(fixture()) as AdultTargets;
      expect(result.bmr, 1788.75);
      expect(result.tdee, closeTo(3085.59375, 1e-8));
      expect(
        [
          result.bmr.round(),
          result.tdee.round(),
          result.energyKcal.round(),
          result.proteinGrams,
        ],
        [1789, 3086, 2586, 144],
      );
    },
  );
  for (final sex in FormulaSex.values) {
    for (final (activity, factor, protein) in [
      (Activity.low, 1.2, 0.8),
      (Activity.medium, 1.55, 1.4),
      (Activity.high, 1.725, 1.8),
    ]) {
      for (final (goal, adjustment) in [
        (WeightGoal.lose, -500),
        (WeightGoal.maintain, 0),
        (WeightGoal.gain, 300),
      ]) {
        test('${sex.name}, ${activity.name}, ${goal.name}', () {
          final r =
              calculateTargets(
                    fixture(kg: 90, sex: sex, activity: activity, goal: goal),
                  )
                  as AdultTargets;
          final bmr = sex == FormulaSex.male ? 1888.75 : 1722.75;
          expect(r.bmr, bmr);
          expect(r.tdee, closeTo(bmr * factor, 1e-8));
          expect(r.energyKcal, closeTo(bmr * factor + adjustment, 1e-8));
          expect(r.proteinGrams, closeTo(90 * protein, 1e-8));
          expect(r.proteinGrams, lessThanOrEqualTo(90 * 2.0));
        });
      }
    }
    test('applies the ${sex.name} lower bound', () {
      final r =
          calculateTargets(
                fixture(
                  kg: 45,
                  cm: 150,
                  age: 60,
                  sex: sex,
                  activity: Activity.low,
                ),
              )
              as AdultTargets;
      expect(r.energyKcal, sex == FormulaSex.male ? 1500 : 1200);
    });
  }
  test(
    'younger ages cannot reach adult calculations or persist adult inputs',
    () {
      for (final age in [16, 17]) {
        expect(calculateTargets(Profile(age: age)), isA<BalancedHabits>());
        expect(() => fixture(age: age), throwsArgumentError);
        final restored = Profile.fromJson({...fixture().toJson(), 'age': age});
        expect(restored.adult, isNull);
        expect(restored.toJson(), isNot(contains('adult')));
      }
      expect(calculateTargets(fixture(age: 18)), isA<AdultTargets>());
      expect(() => Profile(age: 15), throwsArgumentError);
      expect(() => Profile(age: 18), throwsArgumentError);
    },
  );
  test('invalid or wrong-unit values cannot be saved', () {
    for (final kg in [0.0, -1.0, double.infinity, double.nan, 1000.0]) {
      expect(() => fixture(kg: kg), throwsArgumentError);
    }
    expect(() => fixture(cm: 1.75), throwsArgumentError);
    expect(() => fixture(age: 110, kg: 10, cm: 50), throwsArgumentError);
    expect(() => fixture(age: 121), throwsArgumentError);
  });
  test('profile, choices and allergies survive a storage round trip', () {
    final p = Profile(
      age: 22,
      adult: fixture().adult,
      preferences: {FoodPreference.dairyFree},
      restrictions: ' sesame ',
    );
    final restored = Profile.fromJson(jsonDecode(jsonEncode(p.toJson())));
    expect(restored.toJson(), p.toJson());
    expect(restored.restrictions, 'sesame');
    expect(() => Profile.fromJson({'version': 2}), throwsFormatException);
  });
  test('numeric input accepts Arabic and Persian digits and decimal feet', () {
    expect(readDecimal(' ٧٢٫٥ '), 72.5);
    expect(readDecimal('۱۷۵'), 175);
    for (final input in ['12foo', '-5', 'NaN', 'Infinity', '']) {
      expect(readDecimal(input), isNull);
    }
    expect(
      readDecimal(compactDecimal(175 / centimetersPerFoot))! *
          centimetersPerFoot,
      closeTo(175, 0.0001),
    );
    expect(
      readDecimal(compactDecimal(80 / kilogramsPerPound))! * kilogramsPerPound,
      closeTo(80, 0.0001),
    );
    expect(compactDecimal(100), '100');
  });
}
