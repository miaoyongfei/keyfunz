import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String phone;
  final String password;

  const AuthLoginRequested({required this.phone, required this.password});

  @override
  List<Object?> get props => [phone, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String phone;
  final String password;
  final String invitationCode;

  const AuthRegisterRequested({
    required this.phone,
    required this.password,
    required this.invitationCode,
  });

  @override
  List<Object?> get props => [phone, password, invitationCode];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
