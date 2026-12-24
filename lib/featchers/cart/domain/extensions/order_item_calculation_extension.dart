import 'package:apex_restaurant/featchers/calculation/data/models/calculation_requests.dart';
import 'package:apex_restaurant/featchers/pos/domain/entities/order_item.dart';

extension OrderItemsCalculationExtension on List<OrderItem> {
  List<EditItemOfListCalculationRequest> toEditItemOfListRequests({
    required double vatRatio,
    required int posTypeId,
    bool toHold = false,
  }) {
    return map((item) {
      final sizeDiscount = item.selectedSize?.discountForPosType(posTypeId);

      // A size discount is scoped to its configured POS type(s).
      // If this size has POS-specific discounts but none matches the newly
      // selected type, explicitly clear the old item discount on the server.
      final hasPosTypeDiscountConfiguration =
          item.selectedSize?.discounts?.any(
            (entry) => entry?.discount != null,
          ) ==
          true;
      final hasMatchingSizeDiscount = sizeDiscount != null;
      final shouldClearOldSizeDiscount =
          hasPosTypeDiscountConfiguration && !hasMatchingSizeDiscount;

      final discountValue = hasMatchingSizeDiscount
          ? sizeDiscount.discountValue
          : shouldClearOldSizeDiscount
          ? 0.0
          : item.discount;

      final discountNatural = hasMatchingSizeDiscount
          ? sizeDiscount.discountNatural
          : shouldClearOldSizeDiscount
          ? 0
          : (item.isPercentageDiscount ? 1 : 0);

      final isAutoDiscount = hasMatchingSizeDiscount
          ? true
          : shouldClearOldSizeDiscount
          ? false
          : item.isAutoDiscount;
      final discountrequest = DiscountOnItemRequest(
        discountNatural: toHold ? 0 : discountNatural,
        discountValue: toHold ? 0 : discountValue,
        isAutoDiscount: toHold ? false : isAutoDiscount,
        minimumCharge: hasMatchingSizeDiscount && !toHold
            ? sizeDiscount.minInvoiceNet
            : 0,
        maximumDiscount: hasMatchingSizeDiscount && !toHold
            ? sizeDiscount.maxDiscountValue
            : 0,
      );
      return EditItemOfListCalculationRequest(
        itemId: item.menuItem.itemId,
        transactionId: item.transactionId,
        qty: item.quantity.toDouble(),
        unitPrice: item.unitBasePrice,
        vatRatio: vatRatio,
        isTobacco: item.menuItem.isTobaccoTax ?? false,
        additives: item.addons.map((addon) => addon.toJson()).toList(),
        discountOnItem: discountrequest,
      );
    }).toList();
  }
}
