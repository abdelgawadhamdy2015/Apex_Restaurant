import 'package:apex_restaurant/featchers/calculation/data/models/calculation_requests.dart';
import 'package:apex_restaurant/featchers/pos/domain/entities/order_item.dart';

extension OrderItemsCalculationExtension on List<OrderItem> {
  List<EditItemOfListCalculationRequest> toEditItemOfListRequests({
    required double vatRatio,
    required int posTypeId,
  }) {
    return map((item) {
      final sizeDiscount = item.selectedSize?.discountForPosType(posTypeId);

      // A size discount is scoped to its configured POS type(s).
      // If this size has POS-specific discounts but none matches the newly
      // selected type, explicitly clear the old item discount on the server.
      final hasPosTypeDiscountConfiguration = item.selectedSize?.discounts
              ?.any((entry) => entry?.discount != null) ==
          true;
      final hasSizeDiscount =
          sizeDiscount != null && sizeDiscount.discountValue > 0;
      final shouldClearOldSizeDiscount =
          hasPosTypeDiscountConfiguration && sizeDiscount == null;

      final discountValue = shouldClearOldSizeDiscount
          ? 0.0
          : hasSizeDiscount
          ? sizeDiscount.discountValue
          : item.discount;

      final discountNatural = shouldClearOldSizeDiscount
          ? 0
          : hasSizeDiscount
          ? sizeDiscount.discountNatural
          : (item.isPercentageDiscount ? 1 : 0);

      final isAutoDiscount = shouldClearOldSizeDiscount
          ? false
          : hasSizeDiscount
          ? true
          : item.isAutoDiscount;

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
