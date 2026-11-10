enum PaymentType {
  cod,
  online,
  wallet,
  unknown;

  static PaymentType fromString(String? value) {
    if (value == null) return unknown;
    final lowercase = value.toLowerCase();
    if (lowercase.contains('cod') || lowercase.contains('cash')) return cod;
    if (lowercase.contains('online') || lowercase.contains('card') || 
        lowercase.contains('moyasar') || lowercase.contains('paytabs')) {
      return online;
    }
    if (lowercase.contains('wallet')) return wallet;
    return unknown;
  }
}

enum OrderPaymentStatus {
  paid,
  unpaid,
  pending,
  failed,
  unknown;

  static OrderPaymentStatus fromString(String? value) {
    if (value == null) return unknown;
    final lowercase = value.toLowerCase();
    switch (lowercase) {
      case 'paid':
      case 'captured':
        return paid;
      case 'unpaid':
      case 'not_paid':
        return unpaid;
      case 'pending':
      case 'processing':
        return pending;
      case 'failed':
      case 'declined':
        return failed;
      default:
        return unknown;
    }
  }
}
