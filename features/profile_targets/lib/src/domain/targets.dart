import 'dart:math' as math;
import 'profile.dart';

sealed class ProfileExperience {
  const ProfileExperience();
}

final class BalancedHabits extends ProfileExperience {
  const BalancedHabits();
}

final class AdultTargets extends ProfileExperience {
  const AdultTargets({
    required this.bmr,
    required this.tdee,
    required this.energyKcal,
    required this.proteinGrams,
  });
  final double bmr, tdee, energyKcal, proteinGrams;
}

/// Project documentation, section 3.4. Keep full precision until display.
ProfileExperience calculateTargets(Profile profile) {
  final data = profile.adult;
  if (data == null) return const BalancedHabits();
  final bmr = data.basalRateAt(profile.age);
  final (activityFactor, proteinFactor) = switch (data.activity) {
    Activity.low => (1.2, 0.8),
    Activity.medium => (1.55, 1.4),
    Activity.high => (1.725, 1.8),
  };
  final adjustment = switch (data.goal) {
    WeightGoal.lose => -500,
    WeightGoal.maintain => 0,
    WeightGoal.gain => 300,
  };
  final tdee = bmr * activityFactor;
  final minimum = data.sex == FormulaSex.male ? 1500.0 : 1200.0;
  return AdultTargets(
    bmr: bmr,
    tdee: tdee,
    energyKcal: math.max(minimum, tdee + adjustment),
    proteinGrams: data.weightKg * math.min(proteinFactor, 2.0),
  );
}
