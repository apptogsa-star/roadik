class HomeCoupon {
  final String code;
  final String discountLabel;

  const HomeCoupon({required this.code, required this.discountLabel});

  factory HomeCoupon.fromMap(Map<String, dynamic> map) {
    return HomeCoupon(
      code: map['code']?.toString() ?? '',
      discountLabel:
          map['discount_label']?.toString() ?? map['code']?.toString() ?? '',
    );
  }
}
