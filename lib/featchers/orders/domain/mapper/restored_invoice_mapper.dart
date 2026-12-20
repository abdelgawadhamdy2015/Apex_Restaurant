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
          ? _mapReturnInvoiceDiscountShares(rawItems)
          : const <String, double>{},
    );
  }
}


/// Keeps the invoice-discount share assigned by the original invoice API.
/// These values belong to the sold quantity and must never be reallocated
/// after a line is removed from the return cart.
Map<String, double> _mapReturnInvoiceDiscountShares(
  List<RestoredInvoiceItem> rawItems,
) {
  final shares = <String, double>{};

  for (final item in rawItems) {
    final transactionId = item.transactionId;
    final share = item.splitedDiscountValue ?? 0.0;

    if (transactionId == null || transactionId == 0 || share <= 0) continue;
    shares[transactionId.toString()] = share;
  }

  return shares;
}
