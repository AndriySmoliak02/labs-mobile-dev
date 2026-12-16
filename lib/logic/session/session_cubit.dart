import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_06/domain/profile.dart';
import 'package:lab_06/domain/profile_repository.dart';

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

  Future<void> register(String name, String email, String password) async {
    emit(SessionState(profile: state.profile, isBusy: true));
    final profile = UserProfile(name: name.trim(), email: email.trim());
    try {
      await _repository.register(profile, password);
      emit(SessionState(profile: profile));
    } on ProfileRepositoryException catch (error) {
      emit(SessionState(profile: state.profile, error: error.message));
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(SessionState(profile: state.profile, isBusy: true));
    try {
      final profile = await _repository.signIn(email, password);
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
