import 'package:equatable/equatable.dart';

enum AuthChannel { email, whatsapp }

class AuthChallenge extends Equatable {
  final AuthChannel channel;
  final String identifier;
  final String? phoneCountryIso2;

  const AuthChallenge.email(this.identifier)
    : channel = AuthChannel.email,
      phoneCountryIso2 = null;

  const AuthChallenge.phone({
    required this.identifier,
    required this.phoneCountryIso2,
  }) : channel = AuthChannel.whatsapp;

  bool get isEmail => channel == AuthChannel.email;

  String get label {
    if (isEmail) return identifier;
    final digits = identifier.replaceAll(RegExp(r'\D'), '');
    final nationalNumber =
        phoneCountryIso2?.toUpperCase() == 'EG' && digits.startsWith('0')
        ? digits.substring(1)
        : digits;
    return '+20 $nationalNumber';
  }

  @override
  List<Object?> get props => [channel, identifier, phoneCountryIso2];
}
