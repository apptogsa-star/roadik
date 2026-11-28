import 'package:roadik/features/more/domain/entities/privacy_policy.dart';

export 'package:roadik/features/more/domain/entities/privacy_policy.dart';

class PrivacyResponse {
  final bool status;
  final String message;
  final List<PrivacyPolicy> data;

  PrivacyResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory PrivacyResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final rawPolicies =
        data['privacy_policies'] ??
        data['privacy_policy'] ??
        data['privacy'] ??
        data['terms'] ??
        data['pages'] ??
        json['data'];

    return PrivacyResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: _parsePolicies(rawPolicies),
    );
  }

  static List<PrivacyPolicy> _parsePolicies(dynamic rawPolicies) {
    if (rawPolicies is List) {
      return rawPolicies
          .map(
            (x) => PrivacyPolicyModel.fromJson(
              Map<String, dynamic>.from(x as Map),
            ),
          )
          .toList();
    }
    if (rawPolicies is String && rawPolicies.trim().isNotEmpty) {
      return [PrivacyPolicy(id: 0, title: '', description: rawPolicies)];
    }
    return const [];
  }
}

class PrivacyPolicyModel {
  static PrivacyPolicy fromJson(Map<String, dynamic> json) {
    return PrivacyPolicy(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? json['name']?.toString() ?? '',
      description:
          json['description']?.toString() ??
          json['content']?.toString() ??
          json['body']?.toString() ??
          '',
    );
  }
}
