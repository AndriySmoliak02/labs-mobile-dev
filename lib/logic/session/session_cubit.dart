import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_07/domain/profile.dart';
import 'package:lab_07/domain/profile_repository.dart';

class SessionState {
  const SessionState({this.profile, this.isBusy = false, this.error});

  final UserProfile? profile;
  final bool isBusy;
  final String? error;
}

class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._repository, UserProfile? initialProfile)
    : super(SessionState(profile: initialProfile));

  final ProfileRepository _repository;

  Future<void> signIn(String name, String email) async {
    emit(SessionState(profile: state.profile, isBusy: true));
    final profile = UserProfile(name: name.trim(), email: email.trim());
    try {
      await _repository.saveProfile(profile);
      emit(SessionState(profile: profile));
    } on ProfileRepositoryException catch (error) {
      emit(SessionState(profile: state.profile, error: error.message));
    }
  }

  Future<void> signOut() async {
    emit(SessionState(profile: state.profile, isBusy: true));
    try {
      await _repository.clearProfile();
      emit(const SessionState());
    } on ProfileRepositoryException catch (error) {
      emit(SessionState(profile: state.profile, error: error.message));
    }
  }
}
