class PortalAnalytics {
  const PortalAnalytics({
    required this.summary,
    required this.advanced,
    required this.gates,
    required this.usage,
  });

  final Map<String, dynamic> summary;
  final Map<String, dynamic>? advanced;
  final Map<String, dynamic> gates;
  final Map<String, dynamic> usage;

  bool get canSuggestUpgrade =>
      advanced == null &&
      gates['has_live_presence'] == true &&
      gates['has_advanced_dashboard'] == false;

  factory PortalAnalytics.fromJson(Map<String, dynamic> json) =>
      PortalAnalytics(
        summary: _optionalMap(json['summary']),
        advanced: json['advanced_available'] == true && json['advanced'] is Map
            ? _optionalMap(json['advanced'])
            : null,
        gates: _optionalMap(json['gates']),
        usage: _optionalMap(json['usage']),
      );
}

Map<String, dynamic> _optionalMap(dynamic data) =>
    data is Map ? Map<String, dynamic>.from(data) : const {};
