import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<User?> getCurrentUser();
  Future<User> login(String phone, String password);
  Future<User> register(String phone, String password, String invitationCode);
  Future<void> logout();
  Future<bool> isPhoneRegistered(String phone);
  Future<bool> isInvitationCodeValid(String code);
  Future<void> useInvitationCode(String code, int userId);
}
