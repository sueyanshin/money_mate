import 'package:equatable/equatable.dart';
import 'package:money_mate/models/user_model.dart';

class ProfileState extends Equatable {
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;

  const new({this.user, this.isLoading = false, this.errorMessage});

  ProfileState copyWith({
    UserModel? user,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [user, isLoading, errorMessage];
}
