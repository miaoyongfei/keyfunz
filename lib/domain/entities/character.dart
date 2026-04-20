import 'package:equatable/equatable.dart';

class Character extends Equatable {
  final int? id;
  final int userId;
  final String name;
  final String? bio;
  final int avatarId;
  final String themeId;
  final String? title;
  final String? avatarFrame;
  final int hasSeenGuide;
  final DateTime createdAt;

  const Character({
    this.id,
    required this.userId,
    required this.name,
    this.bio,
    required this.avatarId,
    required this.themeId,
    this.title,
    this.avatarFrame,
    this.hasSeenGuide = 0,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        bio,
        avatarId,
        themeId,
        title,
        avatarFrame,
        hasSeenGuide,
        createdAt,
      ];

  Character copyWith({
    int? id,
    int? userId,
    String? name,
    String? bio,
    int? avatarId,
    String? themeId,
    String? title,
    String? avatarFrame,
    int? hasSeenGuide,
    DateTime? createdAt,
  }) {
    return Character(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      avatarId: avatarId ?? this.avatarId,
      themeId: themeId ?? this.themeId,
      title: title ?? this.title,
      avatarFrame: avatarFrame ?? this.avatarFrame,
      hasSeenGuide: hasSeenGuide ?? this.hasSeenGuide,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
