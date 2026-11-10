import 'package:roadik/features/auth/data/models/user_model.dart';

sealed class LoginResult {}

class LoginSuccess extends LoginResult {
  final UserModel user;
  LoginSuccess(this.user);
}
