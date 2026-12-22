part of '../../presentation/bloc/cart_state.dart';

extension CartStateReturnCalculation on CartState {
  CalculationResult calculateReturnResult(ReturnInvoiceContext ctx) {
    final lines = <ReturnLineInput>[];

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final parentTx = _parentTxIdFor(item, i);
      final originalQuantity = item.quantity.toDouble();
      final availableQuantity = mode
          .quantityOf(item)
          .clamp(0.0, originalQuantity)
          .toDouble();

      // Main item:
      // - quantity is the original sold quantity and the discount-share base.
      // - availableQuantity is the remaining quantity eligible for return.
      // ReturnInvoiceCalculator prorates both item and invoice discounts by
      // availableQuantity / originalQuantity.
      lines.add(
        ReturnLineInput(
          transactionId: parentTx,
          unitPrice: _unitPriceOf(item),
          soldQuantity: originalQuantity,
          returnedQuantity: availableQuantity,
          ownDiscountValue: item.discount,
          ownDiscountIsPercentage: item.isPercentageDiscount,
          isTobacco: item.menuItem.isTobaccoTax ?? false,
          invoiceDiscountShare:
              returnInvoiceDiscountShares[parentTx] ?? 0.0,
        ),
      );

      // Additives are expanded into one entry per original unit when restored.
      // Therefore group.length is the original sold quantity, while
      // availableQuantity is the remaining quantity eligible for return.
      final grouped = <String, List<AdditiveModel>>{};
      for (final addon in item.addons) {
        grouped.putIfAbsent(addon.id, () => []).add(addon);
      }

      for (final group in grouped.values) {
        final first = group.first;
        final originalAddonQuantity = group.length.toDouble();
        final availableAddonQuantity = (first.availableQuantity ??
                originalAddonQuantity)
            .clamp(0.0, originalAddonQuantity)
            .toDouble();

        lines.add(
          ReturnLineInput(
            transactionId: _addonTxId(first, parentTx),
            unitPrice: first.price,
            soldQuantity: originalAddonQuantity,
            returnedQuantity: availableAddonQuantity,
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
