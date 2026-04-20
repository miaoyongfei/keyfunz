import 'dart:convert';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_database.dart';

class AuthRepositoryImpl implements AuthRepository {
  final LocalDatabase _database;

  AuthRepositoryImpl(this._database);

  String _hashPassword(String password) {
    // Simple hash for demo purposes
    // In production, use bcrypt or similar
    final bytes = utf8.encode(password + 'keyfunz_salt');
    final hash = base64.encode(bytes);
    return hash;
  }

  @override
  Future<User?> getCurrentUser() async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      limit: 1,
      orderBy: 'id DESC',
    );
    if (maps.isEmpty) return null;
    return User(
      id: maps.first['id'] as int,
      phone: maps.first['phone'] as String,
      passwordHash: maps.first['password_hash'] as String,
      createdAt: DateTime.parse(maps.first['created_at'] as String),
      updatedAt: DateTime.parse(maps.first['updated_at'] as String),
    );
  }

  @override
  Future<User> login(String phone, String password) async {
    final db = await _database.database;
    final passwordHash = _hashPassword(password);

    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'phone = ? AND password_hash = ?',
      whereArgs: [phone, passwordHash],
    );

    if (maps.isEmpty) {
      throw Exception('手机号或密码错误');
    }

    return User(
      id: maps.first['id'] as int,
      phone: maps.first['phone'] as String,
      passwordHash: maps.first['password_hash'] as String,
      createdAt: DateTime.parse(maps.first['created_at'] as String),
      updatedAt: DateTime.parse(maps.first['updated_at'] as String),
    );
  }

  @override
  Future<User> register(String phone, String password, String invitationCode) async {
    final db = await _database.database;

    // Check if phone already exists
    final existing = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
    );
    if (existing.isNotEmpty) {
      throw Exception('该手机号已注册');
    }

    // Check invitation code
    final codeValid = await isInvitationCodeValid(invitationCode);
    if (!codeValid) {
      throw Exception('邀请码无效或已被使用');
    }

    final now = DateTime.now();
    final passwordHash = _hashPassword(password);

    final userId = await db.insert('users', {
      'phone': phone,
      'password_hash': passwordHash,
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    });

    // Mark invitation code as used
    await useInvitationCode(invitationCode, userId);

    return User(
      id: userId,
      phone: phone,
      passwordHash: passwordHash,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<void> logout() async {
    // Clear local session if needed
  }

  @override
  Future<bool> isPhoneRegistered(String phone) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
    );
    return maps.isNotEmpty;
  }

  @override
  Future<bool> isInvitationCodeValid(String code) async {
    final db = await _database.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invitation_codes',
      where: 'code = ? AND used = 0',
      whereArgs: [code],
    );
    return maps.isNotEmpty;
  }

  @override
  Future<void> useInvitationCode(String code, int userId) async {
    final db = await _database.database;
    await db.update(
      'invitation_codes',
      {
        'used': 1,
        'used_by_user_id': userId,
        'used_at': DateTime.now().toIso8601String(),
      },
      where: 'code = ?',
      whereArgs: [code],
    );
  }
}
