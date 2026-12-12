import 'package:flutter/material.dart';

/// Bilingual UI copy matching the Arabic (RTL) and English (LTR) screenshots.
class AppStrings {
  const AppStrings(this.isArabic);
  final bool isArabic;

  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context).languageCode == 'ar');

  String pick(String ar, String en) => isArabic ? ar : en;

  // Onboarding Step 1 - About You
  String get aboutTitle => pick('عن نفسك', 'About you');
  String get aboutHeadline =>
      pick('خلّينا نبدأ على مهلك', "Let's start with you");
  String get aboutSubtitle => pick(
    'خطوة 1 من 2 · تقدر تعدّل بعدين',
    'Step 1 of 2 · Change these anytime',
  );
  String get weightLabel => pick('الوزن · kg / lb', 'Weight · kg / lb');
  String get heightLabel => pick('الطول · cm / ft', 'Height · cm / ft');
  String get ageLabel => pick('العمر بالسنوات', 'Age in years');
  String get genderLabel => pick('الجنس للمعادلة', 'Gender for formula');
  String get male => pick('ذكر', 'Male');
  String get female => pick('أنثى', 'Female');
  String get formulaOnlyNote => pick(
    'للمعادلة فقط · أو اختار عادات عامة',
    'For the formula only · Or choose general habits',
  );
  String get yourGoalLabel => pick('هدفك دلوقتي', 'Your goal right now');
  String get goalLose => pick('خسارة', 'Lose');
  String get goalMaintain => pick('ثبات', 'Maintain');
  String get goalGain => pick('زيادة', 'Gain');
  String get dailyActivityLabel => pick('النشاط اليومي', 'Daily activity');
  String get youthNote => pick(
    '16-17 سنة؟ هنركز على عادات متوازنة، من غير هدف لخسارة الوزن أو السعرات.',
    'Age 16–17? We focus on balanced habits,\nwithout weight-loss or calorie targets.',
  );
  String get continueBtn => pick('متابعة', 'Continue');
  String get invalidNumberMsg =>
      pick('أدخل قيمة صحيحة', 'Enter a valid number');
  String get invalidAgeMsg =>
      pick('أدخل عمر من 16 إلى 120', 'Enter age 16–120');

  // Onboarding Step 2 - Preferences
  String get prefsTitle => pick('على ذوقك', 'Your preferences');
  String get prefsHeadline =>
      pick('أكل من بيتنا، يناسبك', 'Familiar food, your way');
  String get prefsSubtitle => pick(
    'خطوة 2 من 2 · اختار كل اللي يناسبك',
    'Step 2 of 2 · Choose all that apply',
  );
  String get foodPrefsLabel => pick('تفضيلات أكلك', 'Food preferences');
  String get prefVegetarian => pick('نباتي', 'Vegetarian');
  String get prefDairyFree => pick('بدون ألبان', 'Dairy-free');
  String get prefGlutenFree => pick('بدون جلوتين', 'Gluten-free');
  String get prefNoRestrictions => pick('بدون قيود', 'No restrictions');
  String get allergiesLabel =>
      pick('حساسية أو مكونات تتجنبها', 'Allergies or ingredients to avoid');
  String get noKnownAllergies =>
      pick('لا توجد حساسية معروفة', 'No known allergies');
  String get startingEstimateTitle =>
      pick('هدفك اليومي المبدئي', 'Your starting daily estimate');
  String get startingEstimateNote => pick(
    'ثبات الوزن · تقدير قابل للتعديل',
    'Maintain weight · You can adjust this',
  );
  String get youthEstimateTitle =>
      pick('تفضيلات متوازنة', 'Balanced daily habits');
  String get youthEstimateBody => pick(
    'هنركز على أفكار أكل متوازنة ومناسبة لسِنّك بدون حساب سعرات.',
    'We focus on balanced, age-friendly meal ideas without calorie counting.',
  );
  String get mifflinDisclaimer => pick(
    'بنستخدم معادلة ميفلين سان جيور للبالغين.\nراجع المكونات للحساسية قبل الأكل.',
    'Based on Mifflin–St Jeor for adults.\nAlways check ingredients for allergens.',
  );
  String get startMyDayBtn => pick('ابدأ يومك', 'Start my day');

  // Navigation Tabs
  String get navToday => pick('اليوم', 'Today');
  String get navPlan => pick('خطتي', 'Plan');
  String get navProgress => pick('تقدمي', 'Progress');
  String get navMove => pick('حركتك', 'Move');

 String todayGreetingFor(String name) {
  final n = name.trim();
  if (n.isEmpty) return pick('أهلاً', 'Hi there');
  return pick('أهلاً يا $n', 'Hi, $n');
}
  String get todayDateSubtitle => pick(
    'الأحد، 2 يونيو · كل خطوة بتفرق',
    'Sunday, 2 June · Every step counts',
  );
  String get todaysCalories => pick('سعرات اليوم', "Today's calories");
  String get kcalLeft => pick('متبقي', 'kcal left');
  String get consumedLabel => pick('تم تناولها', 'consumed');
  String get targetLabel => pick('الهدف', 'target');
  String get editableEstimate =>
      pick('تقدير قابل للتعديل', 'An editable estimate');
  String get protein => pick('بروتين', 'Protein');
  String get carbs => pick('كارب', 'Carbs');
  String get fat => pick('دهون', 'Fat');
  String get onYourPlateToday =>
      pick('من وجباتك النهاردة', 'On your plate today');
  String get mealLoggedHeading => pick('وجبتك اتسجلت', 'Meal logged');
  String get savedSuccess => pick('اتحفظ بنجاح', 'Saved successfully');

  // Meal Plan Screen
  String get mealPlanTitle => pick('خطة أكلك', 'Your meal plan');
  String get planAiNote => pick(
    'اقتراح AI تقديري. راجع المكونات للحساسية.\nاضغط على وجبة لتعديل الحصة أو تبديلها.',
    'AI suggestions are estimates. Check allergens.\nTap a meal to edit the portion or swap it.',
  );
  String get regeneratePlan => pick('تجديد الخطة', 'Regenerate plan');
  String get preparingPlanTitle => pick('بنجهز خطتك', 'Preparing your plan…');
  String get preparingPlanSubtitle => pick(
    'لحظات وتكون جاهزة على ذوقك',
    'Just a moment while we tailor it to your taste',
  );
  String get preparingPlanFooter => pick(
    'أكل مصري · بدون ألبان\nبنراعي تفضيلاتك في كل اقتراح.',
    'Egyptian food · Dairy-free\nWe keep your preferences in every suggestion.',
  );

  // Meal Analysis Screen
  String get mealAnalysisTitle => pick('تحليل الوجبة', 'Meal analysis');
  String get searchMealHint => pick('ابحث عن وجبة…', 'Search a meal…');
  String get tipTitle =>
      pick('إضافة تشبعك أكثر', 'An easy way to add balance');
  String get tipBody => pick(
    'زود خيار وطماطم جنب الفول.\nخضار أكثر وطعم منعش.',
    'Add cucumber and tomato on the side.\nMore veg, a little extra freshness.',
  );
  String get mealDisclaimer => pick(
    '420 سعرة تقديرية · المكونات قابلة للتعديل.\nالتحليل للمساعدة، مش تقييم لأكلك.',
    'Estimated 420 kcal · Ingredients are editable.\nHelpful guidance, not a score for your food.',
  );
  String get confirmAndLog => pick('تأكيد وتسجيل', 'Confirm & log');

  // Progress Screen
  String get progressTitle => pick('تقدمك', 'Your progress');
  String get progressHeadline =>
      pick('تقدمك أكبر من مجرد رقم', "You're more than a number");
  String get currentWeight => pick('الوزن الحالي', 'Current weight');
  String get lastLoggedToday =>
      pick('آخر تسجيل · النهاردة', 'Last logged · Today');
  String get sinceMonthStart => pick('من بداية الشهر', 'Since month start');
  String get trendOverDay =>
      pick('الاتجاه أهم من يوم', 'Trends, not single days');
  String get weightThisMonth => pick('الوزن خلال الشهر', 'Weight this month');
  String get goal72Kg => pick('هدف 72 كجم', 'Goal 72 kg');
  String get logWeightBtn => pick('تسجيل الوزن', 'Log weight');
  String get weightReassurance => pick(
    'الوزن بيتغير طبيعي من يوم ليوم.\nبص على الاتجاه وخد وقتك.',
    'Weight naturally changes day to day.\nLook at the trend and take your time.',
  );
  String get enterWeightPrompt => pick('أدخل وزنك (كجم)', 'Enter weight (kg)');
  String get saveBtn => pick('حفظ', 'Save');
  String get cancelBtn => pick('إلغاء', 'Cancel');

  // Movement Screen
  String get movementTitle => pick('حركتك الأسبوعية', 'Your movement');
  String get movementHeadline =>
      pick('حركة بسيطة، طاقة أكثر', 'A little movement, more energy');
  String get movementSubtitle => pick(
    'أسبوعك المتوازن · مناسب للمبتدئين',
    'A balanced week · Beginner-friendly',
  );
  String get moveAtHomeTitle => pick('حركة خفيفة في البيت', 'Move at home');
  String get moveAtHomeDetails =>
      pick('20 دقيقة · بدون أدوات', '20 min · No equipment');
  String get moveAtHomePace =>
      pick('ابدأ بالراحة اللي تناسبك', 'Move at your own pace');
  String get movementCaption => pick(
    'اختار الشدة اللي تريحك، وخد راحة وقت ما تحتاج.',
    'Choose a comfortable pace. Rest when needed.',
  );
  String get startMovementBtn =>
      pick('ابدأ حركة النهاردة', "Start today's movement");
  String get movementStartedMsg => pick(
    'عاش! بدأنا جلسة 20 دقيقة خفيفة.',
    'Nice! Started a gentle 20-min session.',
  );

  // Quick Profile/Appearance Sheet
  String get settingsTitle => pick('الملف والمظهر', 'Profile & appearance');
  String get languageLabel => pick('اللغة', 'Language');
  String get darkModeLabel => pick('الوضع الداكن', 'Dark mode');
  String get editProfileBtn => pick('تعديل بياناتي', 'Edit my profile');
  String get closeBtn => pick('إغلاق', 'Close');
    // Login Screen
  String get loginTitle => pick('تسجيل الدخول', 'Sign in');
  String get loginHeadline => pick('أهلاً بيك تاني', 'Welcome back');
  String get loginSubtitle => pick(
    'سجّل دخولك وكمّل من حيث وقفت',
    'Sign in to pick up where you left off',
  );
    String get emailLabel => pick('البريد الإلكتروني', 'Email');
  String get emailHint => 'name@example.com';
  String get passwordLabel => pick('كلمة المرور', 'Password');
  String get passwordHint => pick('اكتب كلمة المرور', 'Enter your password');
  String get showPassword => pick('إظهار كلمة المرور', 'Show password');
  String get hidePassword => pick('إخفاء كلمة المرور', 'Hide password');
  String get invalidEmailMsg =>
      pick('أدخل بريد إلكتروني صحيح', 'Enter a valid email');
  String get passwordTooShortMsg => pick(
    'كلمة المرور 6 حروف على الأقل',
    'Password must be at least 6 characters',
  );
    String get loginBtn => pick('تسجيل الدخول', 'Sign in');
  String get loginFailedMsg => pick(
    'تعذّر تسجيل الدخول. جرّب تاني.',
    "Couldn't sign in. Please try again.",
  );
    String get noAccount => pick('ماعندكش حساب؟', "Don't have an account?");
  String get createAccount => pick('إنشاء حساب', 'Create account');
  String get haveAccount => pick('عندك حساب؟', 'Already have an account?');
  String get registerHeadline =>
      pick('أهلاً بيك في Yummy Bite', 'Welcome to Yummy Bite');
  String get registerSubtitle => pick(
    'اعمل حسابك وابدأ بخطوات بسيطة',
    'Create your account and start with small steps',
  );
  String get nameLabel => pick('الاسم', 'Name');
  String get nameHint => pick('اكتب اسمك', 'Enter your name');
  String get confirmPasswordLabel =>
      pick('تأكيد كلمة المرور', 'Confirm password');
  String get invalidNameMsg => pick('أدخل اسمك', 'Enter your name');
  String get passwordMismatchMsg =>
      pick('كلمتا المرور مش متطابقتين', "Passwords don't match");
     String get logoutBtn => pick('تسجيل الخروج', 'Sign out');   
}
