class Coupon {
  final int id;
  final String code;
  final String type; // 'fixed' or 'percentage'
  final double value;

  Coupon({
    required this.id,
    required this.code,
    required this.type,
    required this.value,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      type: json['type'] ?? 'fixed',
      value: double.tryParse(json['value']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'type': type,
      'value': value,
    };
  }
}
