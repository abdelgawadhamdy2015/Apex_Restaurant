import 'package:apex_restaurant/featchers/calculation/data/models/calculation_result.dart';
import 'package:apex_restaurant/featchers/cart/data/enums/cart_enum.dart';
import 'package:apex_restaurant/featchers/cart/data/models/dynamic_discount.dart';
import 'package:apex_restaurant/featchers/cart/data/models/invoice_request.dart';
import 'package:apex_restaurant/featchers/cart/data/models/pos_client_model.dart';
import 'package:apex_restaurant/featchers/cart/data/models/restored_cart_data.dart';
import 'package:apex_restaurant/featchers/cart/data/models/waiter_model.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_bloc.dart';
import 'package:apex_restaurant/featchers/orders/data/model/restored_invoice_model.dart';
import 'package:apex_restaurant/featchers/pos/data/models/category_model.dart';
import 'package:apex_restaurant/featchers/pos/data/models/delivery_company.dart';
import 'package:apex_restaurant/featchers/pos/data/models/restaurant_item.dart';
import 'package:apex_restaurant/featchers/pos/domain/entities/order_item.dart';
import 'package:apex_restaurant/featchers/tables/domain/entities/table_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

part 'restored_invoice_mapper_entities.dart';
part 'restored_invoice_mapper_items.dart';
part 'restored_invoice_mapper_addons.dart';
part 'restored_invoice_mapper_discount.dart';

extension RestoredInvoiceMapper on RestoredInvoiceModel {
  RestoredCartData toRestoredCartData(BuildContext context, {bool? isReturn}) {
    final inv = invoice;
    final rawItems = items ?? const <RestoredInvoiceItem>[];

    final posType = inv?.posType ?? 0;

    // Only pending invoices should use the current restaurant item data.
    // Return invoices and Booking (posType = 3) keep their saved data.
    final isPending = isReturn != true && posType != 3;

    final orderType = _mapRestoredOrderType(inv?.posType);
    final entities = _mapRestoredInvoiceEntities(inv);
    final restoredItems = _mapRestoredInvoiceItems(
      rawItems,
      isReturn: isReturn == true,
      restaurantItems: posFullItemsData ?? const <RestaurantItem>[],
      posType: posType,
      useCurrentItemData: isPending,
    );

    // ---------------------------------------------------------------------
    // Invoice discount
    // 1. Use the discount saved on the invoice.
    // 2. If there is none, the invoice is editable and it is not a return,
    //    apply the active dynamic invoice discount for the same POS type.
    // ---------------------------------------------------------------------
    var discountRequest = _mapRestoredInvoiceDiscount(inv?.invoiceDiscount);
    var invoiceDiscountInfo = inv?.invoiceDiscount;

    final hasSavedDiscount = (discountRequest?.value ?? 0) > 0;
    final canApplyDynamic =
        isReturn != true && (inv?.canEdit ?? true) && !hasSavedDiscount;

    if (canApplyDynamic) {
      final dynamicDiscount = _resolveDynamicInvoiceDiscount(
        context,
        posType: posType,
        items: restoredItems.items,
        availableDiscounts: invoiceDiscounts ?? const [],
      );
      if (dynamicDiscount != null) {
        discountRequest = dynamicDiscount.request;
        invoiceDiscountInfo = dynamicDiscount.info;
      }
    }

    final calculationResult = CalculationResult(
      totalOfItems: (inv?.totalOfItems == 0 && rawItems.isNotEmpty)
          ? inv?.totalInvoicePrice ?? 0
          : inv?.totalOfItems ?? 0,
      totalDiscount: inv?.totalDiscount ?? 0,
      totalInvoice: inv?.totalInvoicePrice ?? 0,
      totalItemDiscount: inv?.totalItemDiscount ?? 0,
      totalTobbacoTAX: inv?.tobaccoTax ?? 0,
      totalVAT: inv?.totalVat ?? 0,
      totalWithVAT: inv?.totalWithVAT ?? 0,
      totalWithoutVAT: inv?.totalWithoutVAT ?? 0,
      deliveryCost: inv?.deliveryCost ?? 0,
      dineInCost: inv?.dineInCost ?? 0,
      net: inv?.net ?? 0,
    );

    return RestoredCartData(
      cartId: inv?.cartId,
      invoiceID: inv?.invoiceId,
      orderNumber: inv?.orderNumber,
      invoiceCode: inv?.invoiceCode,
      invoiceDate: inv?.invoiceDate,
      voucherId: inv?.voucherId,
      items: restoredItems.items,
      changedItems: restoredItems.changedItems,
      orderType: orderType,
      client: entities.client,
      waiter: entities.waiter,
      deliveryMan: entities.deliveryMan,
      deliveryCompany: entities.deliveryCompany,
      table: entities.table,
      restaurantPosDiscountRequest: discountRequest,
      isReturnInvoice: isReturn,
      payments: payments ?? const [],
      totalInvoicePrice: inv?.totalInvoicePrice,
      paidAmount: inv?.paidAmount,
      notes: inv?.notes,
      voucherCode: inv?.voucherCode,
      deliveryCost: inv?.deliveryCost,
      totalVat: inv?.totalVat,
      invoiceSubTypesId: inv?.invoiceSubTypesId,
      priceIncludeVat: inv?.priceIncludeVat,
      invoiceDiscount: invoiceDiscountInfo,
      invoiceDynamicDiscounts: invoiceDiscounts ?? const [],
      calculationResult: calculationResult,
      generalSettings: generalSettings,
      returnInvoiceDiscountShares: isReturn == true
          ? _allocateReturnInvoiceDiscountShares(
              rawItems,
              totalInvoiceDiscount: _originalInvoiceDiscountAmount(inv),
              decimals: generalSettings?.other?.decimals ?? 2,
            )
          : const <String, double>{},
    );
  }
}


/// Gets the actual invoice-level discount amount, excluding item discounts.
/// The split values returned by the API are intentionally not used because
/// their sum may differ from the invoice's effective discount.
double _originalInvoiceDiscountAmount(RestoredInvoiceInfo? invoice) {
  if (invoice == null) return 0.0;

  final totalDiscount = invoice.totalDiscount;
  final totalItemDiscount = invoice.totalItemDiscount;

  if (totalDiscount != null && totalItemDiscount != null) {
    return (totalDiscount - totalItemDiscount)
        .clamp(0.0, double.infinity)
        .toDouble();
  }

  return (invoice.invoiceDiscount?.appliedDiscountValue ?? 0.0)
      .clamp(0.0, double.infinity)
      .toDouble();
}

/// Allocates the original invoice discount over the original invoice lines
/// according to each line's gross value. The result is fixed for the lifetime
/// of this return session; removed lines do not donate their share.
Map<String, double> _allocateReturnInvoiceDiscountShares(
  List<RestoredInvoiceItem> rawItems, {
  required double totalInvoiceDiscount,
  required int decimals,
}) {
  if (totalInvoiceDiscount <= 0 || rawItems.isEmpty) {
    return const <String, double>{};
  }

  final weights = <String, double>{};

  void addLine({
    required int? transactionId,
    required double? price,
    required double? quantity,
  }) {
    if (transactionId == null || transactionId == 0) return;

    final gross = (price ?? 0.0) * (quantity ?? 1.0);
    if (gross <= 0) return;

    final key = transactionId.toString();
    weights[key] = (weights[key] ?? 0.0) + gross;
  }

  final nestedAddonIds = <int>{
    for (final item in rawItems)
      if (item.parentTransactionId == null || item.parentTransactionId == 0)
        for (final addon in item.additives ?? const <RestoredInvoiceAdditive>[])
          if (addon.transactionId != null) addon.transactionId!,
  };

  for (final item in rawItems) {
    final parentId = item.parentTransactionId;
    if (parentId == null || parentId == 0) {
      addLine(
        transactionId: item.transactionId,
        price: item.price ?? item.size?.price ?? item.item?.price,
        quantity: item.quantity,
      );

      for (final addon in item.additives ?? const <RestoredInvoiceAdditive>[]) {
        final txId = addon.transactionId;

        addLine(
          transactionId: txId,
          price: addon.price ?? addon.additive?.price,
          quantity: addon.quantity,
        );
      }
    } else if (!nestedAddonIds.contains(item.transactionId)) {
      // Flat additive rows are included when the API returns them separately.
      addLine(
        transactionId: item.transactionId,
        price: item.price ?? item.item?.price,
        quantity: item.quantity,
      );
    }
  }

  final totalWeight = weights.values.fold<double>(0.0, (sum, v) => sum + v);
  if (totalWeight <= 0) return const <String, double>{};

  final factor = _decimalFactor(decimals);
  final discount = totalInvoiceDiscount.clamp(0.0, totalWeight).toDouble();
  final entries = weights.entries.toList(growable: false);
  final result = <String, double>{};
  var allocated = 0.0;

  for (var i = 0; i < entries.length; i++) {
    final entry = entries[i];
    final isLast = i == entries.length - 1;
    final share = isLast
        ? (discount - allocated)
        : ((discount * entry.value / totalWeight) * factor).roundToDouble() /
              factor;

    final safeShare = share.clamp(0.0, entry.value).toDouble();
    result[entry.key] = safeShare;
    allocated += safeShare;
  }

  return result;
}

double _decimalFactor(int decimals) {
  var factor = 1.0;
  for (var i = 0; i < decimals.clamp(0, 6); i++) {
    factor *= 10;
  }
  return factor;
}
