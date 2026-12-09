/// Pure frontend UI models and static mock data matching the screenshots.
/// No backend logic, persistence, or real nutrition calculations live here.
enum UiGoal { lose, maintain, gain }

enum UiGender { male, female }

enum UiPreference { vegetarian, dairyFree, glutenFree, noRestrictions }

enum UiActivity {
  low(
    arLabel: 'حركة خفيفة · عامل 1.2',
    enLabel: 'Mostly sitting · Factor 1.2',
  ),
  medium(
    arLabel: 'نشاط متوسط · عامل 1.55',
    enLabel: 'Moderate activity · Factor 1.55',
  ),
  high(
    arLabel: 'نشاط عالي · عامل 1.725',
    enLabel: 'Active lifestyle · Factor 1.725',
  );

  const UiActivity({required this.arLabel, required this.enLabel});
  final String arLabel;
  final String enLabel;
}

class UiMeal {
  const UiMeal({
    required this.id,
    required this.arTitle,
    required this.enTitle,
    required this.arMeta,
    required this.enMeta,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.servingGrams,
    this.isFeatured = false,
    this.arTip,
    this.enTip,
  });

  final String id;
  final String arTitle;
  final String enTitle;
  final String arMeta;
  final String enMeta;
  final int kcal;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final int servingGrams;
  final bool isFeatured;
  final String? arTip;
  final String? enTip;
}

class UiDaySchedule {
  const UiDaySchedule({
    required this.arDay,
    required this.enDay,
    required this.arActivity,
    required this.enActivity,
  });

  final String arDay;
  final String enDay;
  final String arActivity;
  final String enActivity;
}

class UiWeightPoint {
  const UiWeightPoint(this.label, this.kg);
  final String label;
  final double kg;
}

class MockUiData {
  static const List<UiMeal> sampleMeals = [
    UiMeal(
      id: 'ful',
      arTitle: 'فول وعيش بلدي',
      enTitle: 'Ful & baladi bread',
      arMeta: 'فطار · 15 دقيقة',
      enMeta: 'Breakfast · 15 min',
      kcal: 420,
      proteinG: 18,
      carbsG: 60,
      fatG: 12,
      servingGrams: 250,
      isFeatured: true,
      arTip: 'زود خيار وطماطم جنب الفول.\nخضار أكثر وطعم منعش.',
      enTip:
          'Add cucumber and tomato on the side.\nMore veg, a little extra freshness.',
    ),
    UiMeal(
      id: 'chicken',
      arTitle: 'غدا · فراخ ورز وسلطة',
      enTitle: 'Lunch · Chicken, rice & salad',
      arMeta: 'مشوي · 30 دقيقة',
      enMeta: 'Grilled · 30 min',
      kcal: 620,
      proteinG: 42,
      carbsG: 65,
      fatG: 16,
      servingGrams: 380,
      arTip: 'ابدأ بطبق السلطة الأخضر قبل الرز.\nشبع أسرع وتوازن أحسن.',
      enTip:
          'Start with the green salad before the rice.\nBetter fullness and steady energy.',
    ),
    UiMeal(
      id: 'lentil',
      arTitle: 'عشا · شوربة عدس وعيش',
      enTitle: 'Dinner · Lentil soup & bread',
      arMeta: 'نباتي · 25 دقيقة',
      enMeta: 'Plant-based · 25 min',
      kcal: 580,
      proteinG: 24,
      carbsG: 78,
      fatG: 14,
      servingGrams: 320,
      arTip: 'عصرة ليمون مع العدس بتعلي امتصاص الحديد وتدي طعم أحلى.',
      enTip:
          'A squeeze of lemon boosts flavor and helps absorb iron naturally.',
    ),
    UiMeal(
      id: 'snack',
      arTitle: 'سناك · فاكهة ومكسرات',
      enTitle: 'Snack · Fruit & nuts',
      arMeta: 'حصة محددة',
      enMeta: 'Portioned serving',
      kcal: 280,
      proteinG: 8,
      carbsG: 32,
      fatG: 14,
      servingGrams: 120,
      arTip: 'شوية مكسرات نية مع الفاكهة بتخلي السكر في الدم أهدى.',
      enTip:
          'Pairing fruit with a handful of raw nuts keeps afternoon energy steady.',
    ),
  ];

  static const List<UiDaySchedule> weeklyMovement = [
    UiDaySchedule(
      arDay: 'الأحد',
      enDay: 'Sun',
      arActivity: 'قوة خفيفة · 20 د',
      enActivity: 'Gentle strength · 20m',
    ),
    UiDaySchedule(
      arDay: 'الإثنين',
      enDay: 'Mon',
      arActivity: 'راحة وتمدد · 5 د',
      enActivity: 'Rest & stretch · 5m',
    ),
    UiDaySchedule(
      arDay: 'الثلاثاء',
      enDay: 'Tue',
      arActivity: 'مشي · 25 د',
      enActivity: 'Walk · 25m',
    ),
    UiDaySchedule(
      arDay: 'الأربعاء',
      enDay: 'Wed',
      arActivity: 'راحة',
      enActivity: 'Rest',
    ),
    UiDaySchedule(
      arDay: 'الخميس',
      enDay: 'Thu',
      arActivity: 'قوة خفيفة · 20 د',
      enActivity: 'Gentle strength · 20m',
    ),
    UiDaySchedule(
      arDay: 'الجمعة',
      enDay: 'Fri',
      arActivity: 'مشي · 30 د',
      enActivity: 'Walk · 30m',
    ),
    UiDaySchedule(
      arDay: 'السبت',
      enDay: 'Sat',
      arActivity: 'راحة',
      enActivity: 'Rest',
    ),
  ];

  static const List<UiWeightPoint> initialWeightPoints = [
    UiWeightPoint('1 Jun', 73.8),
    UiWeightPoint('7 Jun', 73.3),
    UiWeightPoint('14 Jun', 73.5),
    UiWeightPoint('18 Jun', 72.5),
    UiWeightPoint('24 Jun', 71.4),
    UiWeightPoint('28 Jun', 72.0),
  ];

  static const List<(String ar, String en)> planDays = [
    ('ح', 'S'),
    ('ن', 'M'),
    ('ث', 'T'),
    ('ر', 'W'),
    ('خ', 'T'),
    ('ج', 'F'),
    ('س', 'S'),
  ];

  static const List<(String ar, String en)> allergyPresets = [
    ('لا توجد حساسية معروفة', 'No known allergies'),
    ('الفول السوداني والمكسرات', 'Peanuts & tree nuts'),
    ('السمسم والطحينة', 'Sesame & tahini'),
    ('البيض أو السمك', 'Eggs or fish'),
  ];
}
