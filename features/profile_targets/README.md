# Yummy Bite · Profile and targets
Seraj El-Din's **User Data & Calorie Calculation** feature. This Flutter package can run independently through the included demo or be included in the team application as a local path dependency.

## Run the feature
Use Flutter 3.35.7 / Dart 3.9.2 or a compatible version. Run these commands from this folder.

    flutter pub get
    flutter test
    cd example
    flutter pub get
    flutter run -d chrome

For Android, connect a device or start an emulator, run `flutter devices`, then `flutter run -d <device-id>` from `example`. The demo starts in Arabic. Use the language button to switch to English. Use synthetic profiles for demonstrations.

## What to demonstrate
1. Enter a fictional adult profile, select goal and activity, choose the applicable food preferences and enter any ingredients to avoid.
2. Review the estimate, save, then close and reopen the demo on the same device (for web, use the same browser and origin). The profile summary reads the saved profile.
3. Select **Edit profile**, change activity and save. The summary updates from the same calculation that the team's Today and Meal Plan screens can consume.
4. Edit the age to 16 or 17. The flow collects food preferences and saves a balanced-habits experience. Body measurements, weight goals and numeric nutrition targets are excluded in this mode. Reload to confirm that the previous adult fields were removed.

## Integration
Add `yummy_profile_targets` as a path dependency. Import `package:yummy_profile_targets/yummy_profile_targets.dart`. The host provides a Material theme, `GlobalMaterialLocalizations.delegates` and the supported Arabic and English locales. The example provides a full working host.

- Implement `ProfileRepository.load()` and `save(Profile)` for the signed-in UID in the team's data layer. Replace the complete profile payload when saving so old adult-only fields are removed. `Profile.toJson()` produces a versioned record. `Profile.fromJson()` validates and restores it. The authenticated app owns user isolation, sign-out and account switching.
- Create one `ProfileCubit(repository)..load()` above the feature and its consumers. Recreate it when the UID changes. The editor reads that Cubit. Use the `ProfileFlow(onSaved: ...)` callback to navigate after successful persistence. Give a new editor a new route or key when starting a different user's session.
- Today and AI Meal Plan can observe `ProfileState.experience`. Handle the sealed types `AdultTargets` and `BalancedHabits` explicitly. An adult result contains BMR, TDEE, daily energy in kcal and daily protein in grams. For a habits profile, use age-appropriate meal ideas. Read food preferences and restrictions from the saved profile in either case. Empty or failed loads do not publish a result.
- The demo uses device-local secure storage and one demo profile. On web, use localhost or HTTPS. The repository interface is the handoff to the Firebase owner. No Firebase account, API key, external nutrition API or AI call is needed for this feature.

## Decisions and traceability
The final project document, section 1.3 (p. 4), assigns this feature to Seraj. Requirements FR-04 through FR-11 and the calculation rules in section 3.4 (pp. 12–13) guide the implementation. FR-06 is shared with Meal Plan. The exported About You and Your Preferences screens guide the two-step form and the 16–17 flow.

- The model accepts the three documented activity levels and goals. Targets are deterministic, computed in Dart, and rounded only for display. After profile edits, the state recalculates from the saved inputs. The source document's adult worked example is a regression fixture.
- The design specifies a 16–17 habits experience. Below 16 is unsupported in this release candidate pending the team's age-policy decision. Unknown age never produces targets. Age above 120 and obviously out-of-range measurements are rejected as input mistakes. The broad unit-entry bounds are implementation decisions, not clinical criteria.
- Metric values are canonical. Enter weight in kg or lb and height in cm or decimal feet. The fields accept Western, Arabic-Indic and Persian numerals. Preferences support multiple choices. Allergies and other restrictions use a separate text field to retain ingredients not covered by the preset choices.
- Auth, Firestore sync, the Today dashboard, meal generation, logging and progress charts have separate owners. The standalone summary exists to exercise the handoff and edit flow.

## Discussion pointers
| Question | Explanation |
| --- | --- |
| Where are the calculations? | In `lib/src/domain/targets.dart`. The function accepts a validated profile and returns an age-appropriate result without depending on network, storage or widgets. |
| Why a Cubit? | It exposes load, save, error and committed profile state. Two screens observing the same Cubit see the same recalculated result. A failed save can retry without losing the form. |
| How is storage replaceable? | Widgets depend on a Cubit, and the Cubit depends on the `ProfileRepository` interface. The demo and team app can supply different implementations. |
| How do we verify it? | The tests cover formula branches, units, ages, limits, edits, save/retry, duplicate submissions and both language directions. |
