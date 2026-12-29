import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

/// Dart 3 exhaustive sealed hierarchy — compiler forces UI to handle every branch.
sealed class ProfileLoadState extends Equatable {
  const ProfileLoadState();
  @override
  List<Object?> get props => [];
}

final class ProfileIdle extends ProfileLoadState {
  const ProfileIdle();
}

final class ProfileLoading extends ProfileLoadState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileLoadState {
  final String name;
  final int yearsExp;
  final List<String> skills;

  const ProfileLoaded({
    required this.name,
    required this.yearsExp,
    required this.skills,
  });

  @override
  List<Object?> get props => [name, yearsExp, skills];
}

final class ProfileError extends ProfileLoadState {
  final String message;
  final int statusCode;

  const ProfileError({required this.message, required this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class ProfileSealedCubit extends Cubit<ProfileLoadState> {
  ProfileSealedCubit() : super(const ProfileIdle());

  void showLoading() => emit(const ProfileLoading());

  void loadSuccess() => emit(
        const ProfileLoaded(
          name: 'Valki Prasanna Kumar',
          yearsExp: 3,
          skills: ['Flutter', 'Dart 3', 'BLoC', 'Clean Architecture'],
        ),
      );

  void loadFailure() => emit(
        const ProfileError(
          message: 'Session expired — please re-authenticate',
          statusCode: 401,
        ),
      );

  void reset() => emit(const ProfileIdle());
}
