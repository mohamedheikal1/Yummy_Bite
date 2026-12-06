import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:yummy_profile_targets/yummy_profile_targets.dart';

class TestStore implements ProfileRepository {
  Profile? record;
  bool failRead = false, failWrite = false;
  Completer<void>? gate;
  int writes = 0;
  @override
  Future<Profile?> load() async {
    if (failRead) throw StateError('read');
    return record;
  }

  @override
  Future<void> save(Profile value) async {
    writes++;
    if (gate != null) await gate!.future;
    if (failWrite) throw StateError('write');
    record = value;
  }
}

void main() {
  late TestStore store;
  late ProfileCubit cubit;
  setUp(() {
    store = TestStore();
    cubit = ProfileCubit(store);
  });
  tearDown(() => cubit.close());

  test(
    'successful save publishes a result and survives a fresh cubit',
    () async {
      await cubit.load();
      expect(await cubit.save(Profile(age: 16)), isTrue);
      expect(cubit.state.experience, isA<BalancedHabits>());
      final next = ProfileCubit(store);
      await next.load();
      expect(next.state.profile?.age, 16);
      await next.close();
    },
  );

  test(
    'changed inputs recalculate and changing to a youth profile removes adult results',
    () async {
      await cubit.load();
      Profile input(Activity activity) => Profile(
        age: 31,
        adult: AdultInputs(
          weightKg: 75,
          heightCm: 170,
          sex: FormulaSex.male,
          activity: activity,
          goal: WeightGoal.maintain,
        ),
      );
      await cubit.save(input(Activity.low));
      final low = (cubit.state.experience as AdultTargets).energyKcal;
      await cubit.save(input(Activity.medium));
      expect(
        (cubit.state.experience as AdultTargets).energyKcal,
        greaterThan(low),
      );
      await cubit.save(Profile(age: 17));
      expect(cubit.state.experience, isA<BalancedHabits>());
      expect(store.record?.adult, isNull);
    },
  );

  test(
    'failed load can retry and cannot accidentally overwrite the stored profile',
    () async {
      store.failRead = true;
      await cubit.load();
      expect(cubit.state.status, ProfileStatus.loadFailed);
      expect(await cubit.save(Profile(age: 16)), isFalse);
      expect(store.writes, 0);
      store.failRead = false;
      await cubit.load();
      expect(cubit.state.status, ProfileStatus.ready);
    },
  );

  test('failed save keeps previously committed state and can retry', () async {
    store.record = Profile(age: 16);
    await cubit.load();
    store.failWrite = true;
    expect(await cubit.save(Profile(age: 17)), isFalse);
    expect(cubit.state.status, ProfileStatus.saveFailed);
    expect(cubit.state.profile?.age, 16);
    store.failWrite = false;
    expect(await cubit.save(Profile(age: 17)), isTrue);
    expect(store.record?.age, 17);
  });

  test('concurrent submission persists only once', () async {
    await cubit.load();
    store.gate = Completer<void>();
    final first = cubit.save(Profile(age: 17));
    expect(await cubit.save(Profile(age: 16)), isFalse);
    store.gate!.complete();
    expect(await first, isTrue);
    expect(store.writes, 1);
  });
}
