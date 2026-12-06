import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/profile.dart';
import '../domain/targets.dart';

enum ProfileStatus { loading, loadFailed, ready, saving, saveFailed }

class ProfileState {
  ProfileState(this.status, this.profile)
    : experience = profile == null ? null : calculateTargets(profile);
  final ProfileStatus status;
  final Profile? profile;
  final ProfileExperience? experience;
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this.repository)
    : super(ProfileState(ProfileStatus.loading, null));
  final ProfileRepository repository;
  bool _busy = false;

  Future<void> load() async {
    if (_busy) return;
    _busy = true;
    emit(ProfileState(ProfileStatus.loading, null));
    try {
      final profile = await repository.load();
      if (!isClosed) emit(ProfileState(ProfileStatus.ready, profile));
    } catch (_) {
      if (!isClosed) emit(ProfileState(ProfileStatus.loadFailed, null));
    } finally {
      _busy = false;
    }
  }

  Future<bool> save(Profile profile) async {
    if (_busy ||
        state.status == ProfileStatus.loadFailed ||
        state.status == ProfileStatus.loading) {
      return false;
    }
    _busy = true;
    final previous = state.profile;
    emit(ProfileState(ProfileStatus.saving, previous));
    try {
      await repository.save(profile);
      if (isClosed) return false;
      emit(ProfileState(ProfileStatus.ready, profile));
      return true;
    } catch (_) {
      if (!isClosed) emit(ProfileState(ProfileStatus.saveFailed, previous));
      return false;
    } finally {
      _busy = false;
    }
  }
}
