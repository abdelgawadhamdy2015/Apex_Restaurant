part of 'restored_invoice_mapper.dart';

List<AdditiveModel> _mapNestedRestoredAddons(
  List<RestoredInvoiceAdditive>? rawAddons,
  int parentTransactionId,
) {
  final result = <AdditiveModel>[];
  if (rawAddons == null) return result;

  for (final addon in rawAddons) {
    final additiveId =
        (addon.additiveId ?? addon.additive?.id ?? 0).toString();
    final arabicName =
        addon.arabicName ?? addon.additive?.arabicName ?? '';
    final latinName =
        addon.latinName ?? addon.additive?.latinName ?? '';
    final price = addon.price ?? addon.additive?.price ?? 0.0;
    final quantity = (addon.quantity ?? 1).toInt().clamp(1, 1 << 20);

    for (var index = 0; index < quantity; index++) {
      result.add(
        AdditiveModel(
          id: additiveId,
          availableQuantity: addon.availableQuantity,
          invoiceDetailsId: addon.invoiceDetailsId,
          arabicName: arabicName,
          latinName: latinName,
          price: price,
          imagePath: addon.imagePath,
          transactionId: addon.transactionId?.toString(),
          parentTransactionId:
              (addon.parentTransactionId ?? parentTransactionId).toString(),
        ),
      );
    }
  }

  return result;
}

List<AdditiveModel> _mapFlatRestoredAddons(
  List<RestoredInvoiceItem>? flatAddons,
  int parentTransactionId,
) {
  final result = <AdditiveModel>[];
  if (flatAddons == null) return result;

  for (final addon in flatAddons) {
    final additiveId =
        (addon.foodAdditiveId ?? addon.itemId ?? addon.item?.id ?? 0)
            .toString();
    final arabicName =
        addon.itemArabicName ?? addon.item?.arabicName ?? '';
    final latinName =
        addon.itemLatinName ?? addon.item?.latinName ?? '';
    final price = addon.price ?? addon.item?.price ?? 0.0;
    final quantity = (addon.quantity ?? 1).toInt().clamp(1, 1 << 20);

    for (var index = 0; index < quantity; index++) {
      result.add(
        AdditiveModel(
          id: additiveId,
          availableQuantity: addon.availableQuantity,
          invoiceDetailsId: addon.invoiceDetailsId,
          arabicName: arabicName,
          latinName: latinName,
          price: price,
          imagePath: addon.itemImagePath ?? addon.item?.imagePath,
          transactionId: addon.transactionId?.toString(),
          parentTransactionId: parentTransactionId.toString(),
        ),
      );
    }
  }

  return result;
}
