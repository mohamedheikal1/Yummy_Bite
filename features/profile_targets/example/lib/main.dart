import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:yummy_profile_targets/yummy_profile_targets.dart';

void main() => runApp(
  BlocProvider(
    create: (_) => ProfileCubit(DeviceDemoRepository())..load(),
    child: const ProfileDemo(),
  ),
);

/// The standalone demo has a single local profile. The team app will inject
/// its own repository scoped to the currently signed-in Firebase user.
class DeviceDemoRepository implements ProfileRepository {
  static const key = 'yummy_bite.profile_demo.v1';
  final storage = const FlutterSecureStorage();

  @override
  Future<Profile?> load() async {
    final value = await storage.read(key: key);
    return value == null
        ? null
        : Profile.fromJson(jsonDecode(value) as Map<String, dynamic>);
  }

  @override
  Future<void> save(Profile profile) =>
      storage.write(key: key, value: jsonEncode(profile.toJson()));
}

class ProfileDemo extends StatefulWidget {
  const ProfileDemo({super.key});
  @override
  State<ProfileDemo> createState() => _ProfileDemoState();
}

class _ProfileDemoState extends State<ProfileDemo> {
  bool arabic = true;
  bool editing = false;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF13845D);
    return MaterialApp(
      title: 'Yummy Bite',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('ar'), Locale('en')],
      locale: Locale(arabic ? 'ar' : 'en'),
      theme: ThemeData(
        useMaterial3: true,
        fontFamilyFallback: const ["YummyArabic"],
        scaffoldBackgroundColor: const Color(0xFFFAF7F1),
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
        ).copyWith(primary: green, secondaryContainer: const Color(0xFFE7F2EB)),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFFAF7F1)),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 48)),
        ),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: Text(arabic ? 'يامي بايت' : 'Yummy Bite'),
          actions: [
            TextButton.icon(
              onPressed: () => setState(() => arabic = !arabic),
              icon: const Icon(Icons.language),
              label: Text(arabic ? 'English' : 'العربية'),
            ),
          ],
        ),
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            final p = state.profile;
            if (editing ||
                p == null ||
                state.status == ProfileStatus.loading ||
                state.status == ProfileStatus.loadFailed) {
              return ProfileFlow(
                onSaved: (_, _) => setState(() => editing = false),
              );
            }
            final result = state.experience;
            return SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 510),
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        arabic ? 'ملفك الشخصي' : 'Your profile',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 16),
                      if (result is AdultTargets) ...[
                        Text(
                          arabic ? 'تقديرك اليومي' : 'Your daily estimate',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          arabic
                              ? '${result.energyKcal.round()} سعرة حرارية'
                              : '${result.energyKcal.round()} kcal',
                        ),
                        Text(
                          arabic
                              ? '${result.proteinGrams.round()} جم بروتين'
                              : '${result.proteinGrams.round()} g protein',
                        ),
                        Text(
                          arabic
                              ? 'دي تقديرات إرشادية فقط.'
                              : 'These estimates are for general guidance only.',
                        ),
                      ] else
                        Text(
                          arabic
                              ? 'ملفك مخصص للعادات المتوازنة وتفضيلات الأكل.'
                              : 'Your profile focuses on balanced habits and food preferences.',
                        ),
                      if (p.restrictions.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            arabic
                                ? 'مكونات تتجنبها: ${p.restrictions}'
                                : 'Ingredients to avoid: ${p.restrictions}',
                          ),
                        ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () => setState(() => editing = true),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(arabic ? 'تعديل بياناتي' : 'Edit profile'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
