import 'user.dart';

sealed class LoginResult {}

class LoginSuccess extends LoginResult {
  final UserModel user;
  LoginSuccess(this.user);
}

class LoginCancelled extends LoginResult {
  LoginCancelled();
}
