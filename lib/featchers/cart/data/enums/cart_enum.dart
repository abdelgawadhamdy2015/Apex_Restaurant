// ignore_for_file: constant_identifier_names

/// All order fulfilment types the cart screen supports.
enum CartOrderType { FROMBRANCH, TAKEAWAY, DINE_IN, DELIVERY, DELIVERY_COMPANY }

extension CartOrderTypeX on CartOrderType {
  String get arabicLabel {
    switch (this) {
      case CartOrderType.FROMBRANCH:
        return 'سفري';
      case CartOrderType.TAKEAWAY:
        return 'استلام';
      case CartOrderType.DINE_IN:
        return 'محلي';
      case CartOrderType.DELIVERY:
        return 'توصيل';
      case CartOrderType.DELIVERY_COMPANY:
        return 'شركات التوصيل';
    }
  }

  /// Value sent to the backend — adjust to match your API's expected enum/int.
  int get apiValue {
    switch (this) {
      case CartOrderType.TAKEAWAY:
        return 1;
      case CartOrderType.DELIVERY:
        return 2;
      case CartOrderType.DINE_IN:
        return 3;
      case CartOrderType.FROMBRANCH:
        return 4;
      case CartOrderType.DELIVERY_COMPANY:
        return 5;
    }
  }

  /// Whether this order type carries a separate delivery fee in the summary.
  bool get hasDeliveryFee =>
      this == CartOrderType.DELIVERY || this == CartOrderType.DELIVERY_COMPANY;

  /// Whether this type needs a delivery-agent selector.
  bool get needsDeliveryAgent => this == CartOrderType.DELIVERY;

  /// Whether this type needs a waiter + table selector.
  bool get needsWaiterAndTable => this == CartOrderType.DINE_IN;

  /// Whether this type needs a delivery-company selector.
  bool get needsDeliveryCompany => this == CartOrderType.DELIVERY_COMPANY;
}

/// Coupon vs. direct-discount selector on the cart screen.
enum CartDiscountMode { COUPON, DIRECT }

/// Payment method chosen on "إتمام الدفع".
enum PaymentMethod { CASH, CARD }

enum TypeDiscountApplied {
  autoDiscountApplied(1),
  voucherDiscountApplied(2),
  manualDiscountApplied(3);

  final int value;

  const TypeDiscountApplied(this.value);

  static TypeDiscountApplied? fromValue(int? value) {
    if (value == null) return null;

    return TypeDiscountApplied.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TypeDiscountApplied.autoDiscountApplied,
    );
  }
}
