import 'package:apex_restaurant/featchers/calculation/data/models/calculation_requests.dart';
import 'package:apex_restaurant/featchers/pos/domain/entities/order_item.dart';

extension ItemToEditItemRequest on OrderItem {
  CalculationItemModel toEditItemRequest() {
    final unitPrice =
        selectedSize?.price ??
        (menuItem.sizes.isNotEmpty
            ? menuItem.sizes.first.price
            : menuItem.defaultPrice) ??
        0.0;

    return CalculationItemModel(
      itemId: menuItem.itemId,
      unitPrice: unitPrice,
      quantity: quantity.toDouble(),
      discountOnItem: ItemDiscountModel(
        discountValue: discount,
        isAutoDiscount: isAutoDiscount,
        discountNatural: isPercentageDiscount ? 1 : 2,
        minimumCharge: 0,
        maximumDiscount: 0,
      ),
      itemTypeId: menuItem.itemTypeId ?? 0,
      isTobacco: menuItem.isTobaccoTax ?? false,
      transactionId: transactionId,
      parentTransactionId: '',
      itemDiscountValue: 0,
      vatValue: 0,
      spDiscount: 0,
      tobaccoTaxValue: 0,
      name: menuItem.itemNameEn,
      vatRatio: .15,
    );
  }
}
