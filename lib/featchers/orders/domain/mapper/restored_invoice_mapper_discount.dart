part of 'restored_invoice_mapper.dart';

typedef _DynamicInvoiceDiscount = ({
  RestaurantPosDiscountRequest request,
  RestoredInvoiceDiscount info,
});

/// Finds the active dynamic invoice discount for [posType] and, if the
/// minimum / maximum rules allow it, returns it as a request + info pair.
_DynamicInvoiceDiscount? _resolveDynamicInvoiceDiscount(
  BuildContext context, {
  required int posType,
  required List<OrderItem> items,
  required List<DynamicDiscountModel> availableDiscounts,
}) {
  final cart = context.read<CartBloc>().state;

  // activeDiscounts is already filtered by date/time in CartBloc.
  final match = availableDiscounts
      .where((d) => d.posTypeId == posType && d.discount != null)
      .firstOrNull;
  final d = match?.discount;
  if (d == null) return null;

  final value = d.discountValue ?? 0.0;
  if (value <= 0) return null;

  final base = items.fold<double>(
    0.0,
    (sum, i) => sum + i.totalPriceBeforeDiscount,
  );
  if (base <= 0) return null;

  final isPercentage = d.discountNatural == 1;
  var finalValue = value;
  var finalIsPercentage = isPercentage;

  if (isPercentage) {
    final max = d.maxDiscountValue ?? 0.0;
    // Capped percentage is sent as a fixed amount.
    if (max > 0 && base * value / 100 > max) {
      finalValue = max;
      finalIsPercentage = false;
    }
  } else {
    final minNet = d.minInvoiceNET ?? 0.0;
    final vat = (cart.settingsModel?.vat?.vatActive ?? false)
        ? (cart.settingsModel?.vat?.vatDefaultValue ?? 0).toDouble()
        : 0.0;
    final net = (cart.priceIncludeVat && vat > 0)
        ? base / (1 + vat / 100)
        : base;
    if (minNet > 0 && net < minNet) return null;
  }

  return (
    request: RestaurantPosDiscountRequest(
      type: finalIsPercentage ? 1 : 2,
      value: finalValue,
    ),
    info: RestoredInvoiceDiscount(
      id: d.id,
      arabicName: d.arabicName,
      latinName: d.latinName,
      discountType: d.discountType?.value,
      discountNatural: finalIsPercentage ? 1 : 2,
      discountValue: finalValue,
      minInvoiceNET: d.minInvoiceNET,
      maxDiscountValue: d.maxDiscountValue,
    ),
  );
}
