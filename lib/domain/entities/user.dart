import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int? id;
  final String phone;
  final String passwordHash;
  final DateTime createdAt;
  final DateTime updatedAt;

  const User({
    this.id,
    required this.phone,
    required this.passwordHash,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, phone, passwordHash, createdAt, updatedAt];

  User copyWith({
    int? id,
    String? phone,
    String? passwordHash,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
