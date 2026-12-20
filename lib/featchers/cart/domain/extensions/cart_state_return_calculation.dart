part of '../../presentation/bloc/cart_state.dart';

extension CartStateReturnCalculation on CartState {
  CalculationResult calculateReturnResult(ReturnInvoiceContext ctx) {
    final lines = <ReturnLineInput>[];

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final parentTx = _parentTxIdFor(item, i);

      // الصنف الأساسي: الأصلي = quantity ، المرتجع = availableQuantity
      lines.add(
        ReturnLineInput(
          transactionId: parentTx,
          unitPrice: _unitPriceOf(item),
          soldQuantity: item.quantity.toDouble(),
          returnedQuantity: mode.quantityOf(item),
          ownDiscountValue: item.discount,
          ownDiscountIsPercentage: item.isPercentageDiscount,
          isTobacco: item.menuItem.isTobaccoTax ?? false,
          invoiceDiscountShare:
              returnInvoiceDiscountShares[parentTx] ?? 0.0,
        ),
      );

      // الإضافات: نفس تجميع الكالكيوليشن الحالي (حسب id)
      final grouped = <String, List<AdditiveModel>>{};
      for (final a in item.addons) {
        grouped.putIfAbsent(a.id, () => []).add(a);
      }
      for (final group in grouped.values) {
        final first = group.first;
        final returned = group.length.toDouble();
        final avail = first.availableQuantity ?? returned;
        lines.add(
          ReturnLineInput(
            transactionId: _addonTxId(first, parentTx),
            unitPrice: first.price,
            soldQuantity: avail > returned ? avail : returned,
            returnedQuantity: returned,
            invoiceDiscountShare:
                returnInvoiceDiscountShares[_addonTxId(first, parentTx)] ?? 0.0,
          ),
        );
      }
    }

    return const ReturnInvoiceCalculator().calculate(
      lines: lines,
      context: ctx,
      priceIncludesVat: mode.priceIncludesVat(this),
    );
  }
}
