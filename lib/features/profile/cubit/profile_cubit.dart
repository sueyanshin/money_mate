import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_mate/features/profile/cubit/profile_state.dart';
import 'package:money_mate/models/user_model.dart';
import 'package:money_mate/services/auth_service.dart';
import 'package:money_mate/services/user_service.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final UserService _userService;
  final AuthService _authService;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<UserModel?>? _profileSubscription;

  new({required this._userService, required this._authService})
    : super(ProfileState(isLoading: true)) {
    _authSubscription = _authService.authStateChanges.listen((user) {
      if (user != null) {
        listenProfile();
      } else {
        _profileSubscription?.cancel();
        emit(const ProfileState(user: null, isLoading: false));
      }
    });
  }

  void listenProfile() {
    _profileSubscription?.cancel();
    _profileSubscription = _userService.watchUserProfile().listen(
      (profile) {
        if (profile != null) {
          emit(state.copyWith(user: profile, isLoading: false));
        } else {
          final authUser = _authService.currentUser;
          if (authUser != null) {
            emit(
              state.copyWith(
                user: UserModel(
                  uid: authUser.uid,
                  email: authUser.email ?? "",
                  fullName:
                      authUser.displayName ??
                      authUser.email?.split('@').first ??
                      'Money Mate User',
                  createdAt: authUser.metadata.creationTime ?? DateTime.now(),
                ),
                isLoading: false,
              ),
            );
          }
        }
      },
      onError: (e) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ""),
        ),
      ),
    );
  }

  Future<void> updateFullName(String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final authUser = _authService.currentUser;
    if (authUser == null) return;

    final currentUser =
        state.user ??
        UserModel(
          uid: authUser.uid,
          email: authUser.email ?? '',
          fullName: trimmed,
          createdAt: authUser.metadata.creationTime ?? DateTime.now(),
        );
    final previousUser = state.user;
    emit(
      state.copyWith(
        user: currentUser.copyWith(fullName: trimmed),
        isLoading: false,
      ),
    );
    try {
      await _userService.updateFullName(trimmed);
    } catch (e) {
      emit(state.copyWith(user: previousUser));
      rethrow;
    }
  }

  @override
  Future<void> close() {
    _profileSubscription?.cancel();
    _authSubscription?.cancel();
    return super.close();
  }
}
