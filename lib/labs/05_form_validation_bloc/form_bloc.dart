import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

sealed class FormEvent extends Equatable {
  const FormEvent();
  @override
  List<Object?> get props => [];
}

final class EmailChanged extends FormEvent {
  final String email;
  const EmailChanged(this.email);
  @override
  List<Object?> get props => [email];
}

final class PasswordChanged extends FormEvent {
  final String password;
  const PasswordChanged(this.password);
  @override
  List<Object?> get props => [password];
}

final class FormSubmitted extends FormEvent {
  const FormSubmitted();
}

enum FormStatus { editing, submitting, submitted }

class LoginFormState extends Equatable {
  final String email;
  final String password;
  final String? emailError;
  final String? passwordError;
  final FormStatus status;

  const LoginFormState({
    this.email = '',
    this.password = '',
    this.emailError,
    this.passwordError,
    this.status = FormStatus.editing,
  });

  bool get isValid =>
      email.isNotEmpty &&
      password.isNotEmpty &&
      emailError == null &&
      passwordError == null;

  LoginFormState copyWith({
    String? email,
    String? password,
    String? Function()? emailError,
    String? Function()? passwordError,
    FormStatus? status,
  }) =>
      LoginFormState(
        email: email ?? this.email,
        password: password ?? this.password,
        emailError: emailError != null ? emailError() : this.emailError,
        passwordError:
            passwordError != null ? passwordError() : this.passwordError,
        status: status ?? this.status,
      );

  @override
  List<Object?> get props =>
      [email, password, emailError, passwordError, status];
}

class LoginFormBloc extends Bloc<FormEvent, LoginFormState> {
  static final RegExp _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  LoginFormBloc() : super(const LoginFormState()) {
    on<EmailChanged>((event, emit) {
      final err = event.email.isEmpty
          ? 'Email is required'
          : (_emailRe.hasMatch(event.email) ? null : 'Enter a valid email');
      emit(state.copyWith(
        email: event.email,
        emailError: () => err,
        status: FormStatus.editing,
      ));
    });

    on<PasswordChanged>((event, emit) {
      final err = event.password.length < 8 ? 'Minimum 8 characters' : null;
      emit(state.copyWith(
        password: event.password,
        passwordError: () => err,
        status: FormStatus.editing,
      ));
    });

    on<FormSubmitted>((event, emit) async {
      if (!state.isValid) return;
      emit(state.copyWith(status: FormStatus.submitting));
      await Future<void>.delayed(const Duration(milliseconds: 500));
      emit(state.copyWith(status: FormStatus.submitted));
    });
  }
}
