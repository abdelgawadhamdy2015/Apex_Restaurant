import 'package:apex_restaurant/featchers/cart/data/models/invoice_request.dart';

class PaymentErrorHelper {
  static String getUnavailableItemsMessage({
    required List<dynamic> additionData,
    required List<RestaurantPosInvoiceItemRequest> items,
    required bool isArabic,
    required String fallbackMessage,
  }) {
    if (additionData.isEmpty) {
      return fallbackMessage;
    }

    final unavailableIds = additionData.map((id) => id.toString()).toSet();

    final unavailableItems = items
        .where((item) => unavailableIds.contains(item.itemId.toString()))
        .map((item) => isArabic ? item.itemNameAr : item.itemNameEn)
        .where((name) => name.trim().isNotEmpty)
        .toSet()
        .toList();

    if (unavailableItems.isEmpty) {
      return fallbackMessage;
    }

    final itemsNames = unavailableItems.join(isArabic ? '، ' : ', ');

    return isArabic
        ? 'الأصناف التالية غير موجودة أو غير متاحة: $itemsNames'
        : 'The following items are missing or unavailable: $itemsNames';
  }
}
