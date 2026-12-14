import 'package:apex_restaurant/featchers/calculation/data/models/calculation_requests.dart';
import 'package:apex_restaurant/featchers/pos/domain/entities/order_item.dart';

extension OrderItemsCalculationExtension on List<OrderItem> {
  List<EditItemOfListCalculationRequest> toEditItemOfListRequests({
    required double vatRatio,
    required int posTypeId,
  }) {
    return map((item) {
      final sizeDiscount = item.selectedSize?.discountForPosType(posTypeId);

      // Size discount takes priority when configured.
      final hasSizeDiscount =
          sizeDiscount != null && sizeDiscount.discountValue > 0;

      final discountValue = hasSizeDiscount
          ? sizeDiscount.discountValue
          : item.discount;

      final discountNatural = hasSizeDiscount
          ? sizeDiscount.discountNatural
          : (item.isPercentageDiscount ? 1 : 0);

      final isAutoDiscount = hasSizeDiscount ? true : item.isAutoDiscount;

      return EditItemOfListCalculationRequest(
        itemId: item.menuItem.itemId,
        transactionId: item.transactionId,
        qty: item.quantity.toDouble(),
        unitPrice: item.unitBasePrice,
        vatRatio: vatRatio,
        isTobacco: item.menuItem.isTobaccoTax ?? false,
        additives: item.addons.map((addon) => addon.toJson()).toList(),
        discountOnItem: DiscountOnItemRequest(
          discountNatural: discountNatural,
          discountValue: discountValue,
          isAutoDiscount: isAutoDiscount,
          minimumCharge: hasSizeDiscount ? sizeDiscount.minInvoiceNet : 0,
          maximumDiscount: hasSizeDiscount ? sizeDiscount.maxDiscountValue : 0,
        ),
      );
    }).toList();
  }
}
