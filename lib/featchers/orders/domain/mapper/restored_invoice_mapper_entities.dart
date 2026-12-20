part of 'restored_invoice_mapper.dart';

typedef _RestoredInvoiceEntities = ({
  PosClientModel? client,
  WaiterModel? waiter,
  WaiterModel? deliveryMan,
  DeliveryCompanyModel? deliveryCompany,
  TableEntity? table,
});

CartOrderType _mapRestoredOrderType(int? posType) {
  if (posType == null) return CartOrderType.TAKEAWAY;

  return CartOrderType.values.firstWhere(
    (type) => type.apiValue == posType,
    orElse: () => CartOrderType.TAKEAWAY,
  );
}

_RestoredInvoiceEntities _mapRestoredInvoiceEntities(
  RestoredInvoiceInfo? invoice,
) {
  PosClientModel? client;
  final clientId = invoice?.clientId ?? invoice?.client?.id;
  if (clientId != null && clientId != 0) {
    client = PosClientModel(
      id: clientId,
      arabicName:
          invoice?.clientArabicName ?? invoice?.client?.arabicName ?? '',
      latinName: invoice?.clientLatinName ?? invoice?.client?.latinName ?? '',
    );
  }

  WaiterModel? waiter;
  final waiterId = invoice?.waiterId ?? invoice?.waiter?.id;
  if (waiterId != null && waiterId != 0) {
    waiter = WaiterModel(
      id: waiterId,
      arabicName:
          invoice?.waiterArabicName ?? invoice?.waiter?.arabicName ?? '',
      latinName: invoice?.waiterLatinName ?? invoice?.waiter?.latinName ?? '',
    );
  }

  WaiterModel? deliveryMan;
  final deliveryManId = invoice?.deliveryManId ?? invoice?.deliveryMan?.id;
  if (deliveryManId != null && deliveryManId != 0) {
    deliveryMan = WaiterModel(
      id: deliveryManId,
      arabicName:
          invoice?.deliveryManArabicName ??
          invoice?.deliveryMan?.arabicName ??
          '',
      latinName:
          invoice?.deliveryManLatinName ??
          invoice?.deliveryMan?.latinName ??
          '',
    );
  }

  DeliveryCompanyModel? deliveryCompany;
  final companyId = invoice?.deliveryCompanyId ?? invoice?.deliveryCompany?.id;
  if (companyId != null && companyId != 0) {
    deliveryCompany = DeliveryCompanyModel(
      id: companyId,
      arabicName:
          invoice?.deliveryCompanyArabicName ??
          invoice?.deliveryCompany?.arabicName ??
          '',
      latinName:
          invoice?.deliveryCompanyLatinName ??
          invoice?.deliveryCompany?.latinName ??
          '',
    );
  }

  TableEntity? table;
  final String? tableId =
      invoice?.foodTableId?.toString() ?? invoice?.foodTable?.id;
  if (tableId != null && tableId.isNotEmpty && tableId != '0') {
    table = TableEntity(
      id: tableId,
      arabicName:
          invoice?.foodTableArabicName ?? invoice?.foodTable?.arabicName ?? '',
      latinName:
          invoice?.foodTableLatinName ?? invoice?.foodTable?.latinName ?? '',
      serviceRatio: invoice?.foodTable?.serviceRatio ?? 0.0,
    );
  }

  return (
    client: client,
    waiter: waiter,
    deliveryMan: deliveryMan,
    deliveryCompany: deliveryCompany,
    table: table,
  );
}

RestaurantPosDiscountRequest? _mapRestoredInvoiceDiscount(
  RestoredInvoiceDiscount? discount,
) {
  if (discount == null) return null;

  final value = discount.discountValue ?? 0.0;
  if (value <= 0) return null;

  final isPercentage = discount.discountNatural == 1;
  return RestaurantPosDiscountRequest(type: isPercentage ? 1 : 2, value: value);
}
