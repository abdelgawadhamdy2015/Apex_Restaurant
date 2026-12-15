import 'package:apex_restaurant/core/shared/enums/ui_enum.dart';
import 'package:apex_restaurant/core/shared/model/settings_model.dart';
import 'package:apex_restaurant/featchers/calculation/data/models/calculation_result.dart';
import 'package:apex_restaurant/featchers/cart/data/models/check_voucher_response.dart';
import 'package:apex_restaurant/featchers/cart/data/models/dynamic_discount.dart';
import 'package:apex_restaurant/featchers/orders/data/model/restored_invoice_model.dart'
    show RestoredInvoiceDiscount, RestoredInvoicePayment;

import '../enums/cart_enum.dart';
import 'invoice_request.dart';
import 'pos_client_model.dart';
import 'waiter_model.dart';
import '../../../pos/data/models/delivery_company.dart';
import '../../../pos/domain/entities/order_item.dart';
import '../../../tables/domain/entities/table_entity.dart';

class RestoredCartData {
  final String? cartId;
  final int? invoiceID;
  final String? invoiceCode;
  final int? orderNumber;
  final List<OrderItem> items;
  final CalculationResult? calculationResult;
  final String? voucherId;
  final CheckVoucherResponse? voucherData;
  final DateTime? invoiceDate;
  final CartOrderType orderType;
  final PosClientModel? client;
  final WaiterModel? waiter;
  final WaiterModel? deliveryMan;
  final DeliveryCompanyModel? deliveryCompany;
  final TableEntity? table;
  final RestaurantPosDiscountRequest? restaurantPosDiscountRequest;
  final bool? isReturnInvoice;
  final List<RestoredInvoicePayment> payments;
  final double? totalInvoicePrice;
  final double? paidAmount;
  final String? notes;
  final String? voucherCode;
  final double? deliveryCost;
  final double? totalVat;
  final bool? priceIncludeVat;
  final ReturnType? invoiceSubTypesId;
  final RestoredInvoiceDiscount? invoiceDiscount;
  final ClientAddressModel? address;
  final List<DynamicDiscountModel>? invoiceDynamicDiscounts;
  final List<OrderItem>? changedItems;
  final SettingsModel? generalSettings;

  /// RETURN ONLY: each item's share of the original invoice discount for the
  /// sold quantity, keyed by transactionId. Empty for non-return invoices.
  final Map<String, double> returnInvoiceDiscountShares;

  const RestoredCartData({
    required this.items,
    required this.orderType,
    this.client,
    this.waiter,
    this.deliveryMan,
    this.deliveryCompany,
    this.table,
    this.restaurantPosDiscountRequest,
    this.invoiceID,
    this.invoiceCode,
    this.orderNumber,
    this.voucherId,
    this.invoiceDate,
    this.voucherData,
    this.isReturnInvoice = false,
    required this.payments,
    this.totalInvoicePrice,
    this.paidAmount,
    this.notes,
    this.voucherCode,
    this.deliveryCost,
    this.totalVat,
    this.priceIncludeVat,
    this.invoiceSubTypesId,
    this.returnInvoiceDiscountShares = const {},
    this.cartId,
    this.calculationResult,
    this.invoiceDiscount,
    this.address,
    this.invoiceDynamicDiscounts,
    this.changedItems,
    this.generalSettings,
  });
}
