import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/ui_models.dart';
import '../theme/app_theme.dart';
import '../widgets/food_illustration.dart';

class MovementScreen extends StatelessWidget {
  const MovementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.movementTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  s.movementHeadline,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.movementSubtitle,
                  style: TextStyle(fontSize: 13, color: c.textSecondary),
                ),
                const SizedBox(height: 16),
                YummyCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: c.mintSurface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.fitness_center_rounded,
                          color: c.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.moveAtHomeTitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              s.moveAtHomeDetails,
                              style: TextStyle(
                                fontSize: 13,
                                color: c.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              s.moveAtHomePace,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: c.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                YummyCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < MockUiData.weeklyMovement.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: i == MockUiData.weeklyMovement.length - 1
                                ? 0
                                : 12,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                s.isArabic
                                    ? MockUiData.weeklyMovement[i].arDay
                                    : MockUiData.weeklyMovement[i].enDay,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                              Text(
                                s.isArabic
                                    ? MockUiData.weeklyMovement[i].arActivity
                                    : MockUiData.weeklyMovement[i].enActivity,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.movementCaption,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(s.movementStartedMsg),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: Text(s.startMovementBtn),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
