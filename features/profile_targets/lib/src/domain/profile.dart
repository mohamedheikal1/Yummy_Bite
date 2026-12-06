enum FormulaSex { male, female }

enum Activity { low, medium, high }

enum WeightGoal { lose, maintain, gain }

enum FoodPreference { vegetarian, dairyFree, glutenFree }

class AdultInputs {
  const AdultInputs({
    required this.weightKg,
    required this.heightCm,
    required this.sex,
    required this.activity,
    required this.goal,
  });
  final double weightKg;
  final double heightCm;
  final FormulaSex sex;
  final Activity activity;
  final WeightGoal goal;

  // Broad form-entry limits catch unit mistakes. They do not classify health.
  static bool validWeight(double value) =>
      value.isFinite && value >= 10 && value <= 650;
  static bool validHeight(double value) =>
      value.isFinite && value >= 50 && value <= 275;

  double basalRateAt(int age) =>
      10 * weightKg +
      6.25 * heightCm -
      5 * age +
      (sex == FormulaSex.male ? 5 : -161);

  Map<String, Object> toJson() => {
    'weightKg': weightKg,
    'heightCm': heightCm,
    'sex': sex.name,
    'activity': activity.name,
    'goal': goal.name,
  };

  factory AdultInputs.fromJson(Map<String, dynamic> data) => AdultInputs(
    weightKg: (data['weightKg'] as num).toDouble(),
    heightCm: (data['heightCm'] as num).toDouble(),
    sex: FormulaSex.values.byName(data['sex'] as String),
    activity: Activity.values.byName(data['activity'] as String),
    goal: WeightGoal.values.byName(data['goal'] as String),
  );
}

class Profile {
  Profile({
    required this.age,
    this.adult,
    Set<FoodPreference> preferences = const {},
    String restrictions = '',
  }) : preferences = Set.unmodifiable(preferences),
       restrictions = restrictions.trim() {
    if (age < 16 || age > 120) {
      throw ArgumentError.value(
        age,
        'age',
        'Supported ages are 16 through 120.',
      );
    }
    if ((age >= 18) != (adult != null)) {
      throw ArgumentError(
        'Adult measurements must be present only for an adult profile.',
      );
    }
    final inputs = adult;
    if (inputs != null &&
        (!AdultInputs.validWeight(inputs.weightKg) ||
            !AdultInputs.validHeight(inputs.heightCm) ||
            inputs.basalRateAt(age) <= 0)) {
      throw ArgumentError('Check the measurements and units.');
    }
  }
  final int age;
  final AdultInputs? adult;
  final Set<FoodPreference> preferences;
  final String restrictions;

  Map<String, Object?> toJson() => {
    'version': 1,
    'age': age,
    if (adult != null) 'adult': adult!.toJson(),
    'preferences': preferences.map((v) => v.name).toList(),
    'restrictions': restrictions,
  };

  factory Profile.fromJson(Map<String, dynamic> data) {
    if (data['version'] != 1) {
      throw const FormatException('Unknown profile format');
    }
    final age = data['age'] as int;
    return Profile(
      age: age,
      // Never restore adult measurements into a youth experience.
      adult: age >= 18
          ? AdultInputs.fromJson(data['adult'] as Map<String, dynamic>)
          : null,
      preferences: (data['preferences'] as List)
          .cast<String>()
          .map(FoodPreference.values.byName)
          .toSet(),
      restrictions: data['restrictions'] as String,
    );
  }
}

abstract interface class ProfileRepository {
  Future<Profile?> load();
  Future<void> save(Profile profile);
}
