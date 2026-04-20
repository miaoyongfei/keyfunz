class Validators {
  Validators._();

  static final RegExp _phoneRegex = RegExp(r'^1[3-9]\d{9}$');
  static final RegExp _passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d]{8}$',
  );

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入手机号';
    }
    if (!_phoneRegex.hasMatch(value)) {
      return '请输入正确的手机号格式';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入密码';
    }
    if (value.length != 8) {
      return '密码必须为8位';
    }
    if (!_passwordRegex.hasMatch(value)) {
      return '密码必须包含大小写字母和数字';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return '请再次输入密码';
    }
    if (value != password) {
      return '两次输入的密码不一致';
    }
    return null;
  }

  static String? validateInvitationCode(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入邀请码';
    }
    if (value.length != 8) {
      return '邀请码为8位';
    }
    return null;
  }

  static String? validateCharacterName(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入角色名称';
    }
    if (value.length > 15) {
      return '角色名称最多15个字符';
    }
    return null;
  }

  static String? validateCharacterBio(String? value) {
    if (value != null && value.length > 200) {
      return '角色简介最多200字';
    }
    return null;
  }
}
