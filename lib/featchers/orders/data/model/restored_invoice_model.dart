import 'package:apex_restaurant/core/shared/enums/ui_enum.dart';
import 'package:apex_restaurant/core/shared/model/settings_model.dart';
import 'package:apex_restaurant/featchers/cart/data/enums/cart_enum.dart';
import 'package:apex_restaurant/featchers/cart/data/models/dynamic_discount.dart';
import 'package:apex_restaurant/featchers/pos/data/models/restaurant_item.dart';
import 'package:json_annotation/json_annotation.dart';

part 'restored_invoice_model.g.dart';

@JsonSerializable()
class RestoredInvoiceModel {
  final RestoredInvoiceInfo? invoice;
  final List<RestoredInvoiceItem>? items;
  final List<RestoredInvoicePayment>? payments;
  final List<RestaurantItem>? posFullItemsData;
  final SettingsModel? generalSettings;
  @JsonKey(name: 'invoiceDiscount')
  final List<DynamicDiscountModel>? invoiceDiscounts;

  const RestoredInvoiceModel({
    this.invoice,
    this.items,
    this.payments,
    this.posFullItemsData,
    this.generalSettings,
    this.invoiceDiscounts,
  });

  factory RestoredInvoiceModel.fromJson(Map<String, dynamic> json) =>
      _$RestoredInvoiceModelFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredInvoiceModelToJson(this);
}

@JsonSerializable()
class RestoredInvoiceInfo {
  @JsonKey(name: "cart_Id")
  final String? cartId;
  final int? invoiceId;
  final String? invoiceDiscountId;
  final int? orderNumber;
  final String? invoiceCode;
  final DateTime? invoiceDate;
  final int? posType;
  final bool canEdit;
  final String? canEditReasonAr;
  final String? canEditReasonEn;

  final int? foodTableId;
  final String? foodTableArabicName;
  final String? foodTableLatinName;

  final int? waiterId;
  final String? waiterArabicName;
  final String? waiterLatinName;

  final int? deliveryCompanyId;
  final String? deliveryCompanyArabicName;
  final String? deliveryCompanyLatinName;

  final int? deliveryManId;
  final String? deliveryManArabicName;
  final String? deliveryManLatinName;

  final int? clientId;
  final String? clientArabicName;
  final String? clientLatinName;

  final int? personAddressId;
  final RestoredAddress? address;

  final int? personPhoneId;
  final RestoredPhone? phone;

  final String? notes;
  final RestoredInvoiceDiscount? invoiceDiscount;

  final double? totalInvoicePrice;
  final double? paidAmount;
  final double? remain;
  final double? totalVat;
  final double? deliveryCost;
  final double? dineInCost;
  final double? tobaccoTax;
  final double? net;
  final double? totalDiscount;

  final RestoredClient? client;
  final RestoredWaiter? waiter;
  final RestoredDeliveryCompany? deliveryCompany;
  final RestoredDeliveryMan? deliveryMan;
  final RestoredFoodTable? foodTable;
  final RestoredCasher? casher;

  final String? voucherId;
  final String? voucherCode;
  final bool? isReturn;
  final bool? isAccredite;
  final DateTime? orderReceivedTime;
  @JsonKey(fromJson: ReturnType.fromValue, toJson: _returnTypeToJson)
  final ReturnType invoiceSubTypesId;
  final bool? priceIncludeVat;
  final bool? applyVat;
  final bool? priceWithVat;
  final int? roundNumber;
  final double? totalOfItems;
  final double? totalItemDiscount;
  final double? totalWithoutVAT;
  final double? totalWithVAT;
  final int? invoiceTypeId;
  const RestoredInvoiceInfo({
    this.invoiceId,
    this.invoiceDiscountId,
    this.orderNumber,
    this.invoiceCode,
    this.invoiceDate,
    this.posType,
    this.foodTableId,
    this.foodTableArabicName,
    this.foodTableLatinName,
    this.waiterId,
    this.waiterArabicName,
    this.waiterLatinName,
    this.deliveryCompanyId,
    this.deliveryCompanyArabicName,
    this.deliveryCompanyLatinName,
    this.deliveryManId,
    this.deliveryManArabicName,
    this.deliveryManLatinName,
    this.clientId,
    this.clientArabicName,
    this.clientLatinName,
    this.personAddressId,
    this.address,
    this.personPhoneId,
    this.phone,
    this.notes,
    this.invoiceDiscount,
    this.totalInvoicePrice,
    this.paidAmount,
    this.remain,
    this.totalVat,
    this.deliveryCost,
    this.dineInCost,
    this.tobaccoTax,
    this.net,
    this.totalDiscount,
    this.client,
    this.waiter,
    this.deliveryCompany,
    this.deliveryMan,
    this.foodTable,
    this.casher,
    this.voucherId,
    this.voucherCode,
    this.isReturn,
    this.isAccredite,
    this.orderReceivedTime,
    this.canEditReasonAr,
    this.canEditReasonEn,
    this.canEdit = true,
    this.invoiceSubTypesId = ReturnType.nothing,
    this.priceIncludeVat,
    this.cartId,
    this.applyVat,
    this.priceWithVat,
    this.roundNumber,
    this.totalOfItems,
    this.totalItemDiscount,
    this.totalWithoutVAT,
    this.totalWithVAT,
    this.invoiceTypeId,
  });

  factory RestoredInvoiceInfo.fromJson(Map<String, dynamic> json) =>
      _$RestoredInvoiceInfoFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredInvoiceInfoToJson(this);
}

@JsonSerializable()
class RestoredAddress {
  final int? id;
  final String? addressLineAr;
  final String? addressLineEn;
  final String? city;
  final String? street;
  final String? district;
  final String? buildingNo;
  final String? floor;
  final String? apartmentNo;
  final String? landmark;
  final bool? isDefault;
  final int? personsId;
  final bool? isDeleted;
  final dynamic persons;

  const RestoredAddress({
    this.id,
    this.addressLineAr,
    this.addressLineEn,
    this.city,
    this.street,
    this.district,
    this.buildingNo,
    this.floor,
    this.apartmentNo,
    this.landmark,
    this.isDefault,
    this.personsId,
    this.isDeleted,
    this.persons,
  });

  factory RestoredAddress.fromJson(Map<String, dynamic> json) =>
      _$RestoredAddressFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredAddressToJson(this);
}

@JsonSerializable()
class RestoredPhone {
  final int? id;
  final String? phoneNumber;
  final bool? isDefault;
  final int? personsId;
  final bool? isDeleted;
  final dynamic persons;

  const RestoredPhone({
    this.id,
    this.phoneNumber,
    this.isDefault,
    this.personsId,
    this.isDeleted,
    this.persons,
  });

  factory RestoredPhone.fromJson(Map<String, dynamic> json) =>
      _$RestoredPhoneFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredPhoneToJson(this);
}

@JsonSerializable()
class RestoredInvoiceDiscount {
  final String? id;
  final String? arabicName;
  final String? latinName;

  // API integer value.
  final int? discountType;

  final int? discountNatural;
  final double? discountValue;

  @JsonKey(
    fromJson: TypeDiscountApplied.fromValue,
    toJson: typeDiscountAppliedToJson,
  )
  final TypeDiscountApplied? typeInvoiceDiscountApplied;

  final double? appliedDiscountValue;
  final bool? isItemDiscountAutomatic;
  final double? maxDiscountValue;
  final double? minInvoiceNET;
  final DateTime? endDate;
  final String? endTime;
  final int? usingTimeOverAll;
  final bool? isActive;
  final DateTime? startDate;
  final String? startTime;

  const RestoredInvoiceDiscount({
    this.id,
    this.arabicName,
    this.latinName,
    this.discountType,
    this.discountNatural,
    this.discountValue,
    this.typeInvoiceDiscountApplied,
    this.appliedDiscountValue,
    this.isItemDiscountAutomatic,
    this.maxDiscountValue,
    this.minInvoiceNET,
    this.endDate,
    this.endTime,
    this.usingTimeOverAll,
    this.isActive,
    this.startDate,
    this.startTime,
  });

  factory RestoredInvoiceDiscount.fromJson(Map<String, dynamic> json) =>
      _$RestoredInvoiceDiscountFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredInvoiceDiscountToJson(this);
}

@JsonSerializable()
class RestoredInvoiceDiscountOption {
  final AvailableInvoiceDiscount? discount;

  @JsonKey(name: 'posTypeID')
  final int? posTypeId;

  const RestoredInvoiceDiscountOption({this.discount, this.posTypeId});

  factory RestoredInvoiceDiscountOption.fromJson(Map<String, dynamic> json) =>
      _$RestoredInvoiceDiscountOptionFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredInvoiceDiscountOptionToJson(this);
}

@JsonSerializable()
class AvailableInvoiceDiscount {
  final String? id;
  final int? code;
  final String? arabicName;
  final String? latinName;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? startTime;
  final String? endTime;
  final bool? includeFoodAdditions;
  final int? discountType;
  final int? discountNatural;
  final double? discountValue;
  final double? maxDiscountValue;
  final double? minInvoiceNET;

  const AvailableInvoiceDiscount({
    this.id,
    this.code,
    this.arabicName,
    this.latinName,
    this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
    this.includeFoodAdditions,
    this.discountType,
    this.discountNatural,
    this.discountValue,
    this.maxDiscountValue,
    this.minInvoiceNET,
  });

  factory AvailableInvoiceDiscount.fromJson(Map<String, dynamic> json) =>
      _$AvailableInvoiceDiscountFromJson(json);

  Map<String, dynamic> toJson() => _$AvailableInvoiceDiscountToJson(this);
}

@JsonSerializable()
class PosFullItemData {
  final int? itemId;
  final String? itemCode;
  final String? itemNameAr;
  final String? itemNameEn;
  final String? imagePath;
  final int? categoryId;
  final double? defaultPrice;
  final bool? isOffer;
  final int? orderSerial;
  final double? count;
  final List<dynamic>? posTypes;
  final List<PosFullItemSize>? sizes;
  final List<dynamic>? offersItems;
  final bool? isTobaccoTax;
  final int? itemTypeId;

  const PosFullItemData({
    this.itemId,
    this.itemCode,
    this.itemNameAr,
    this.itemNameEn,
    this.imagePath,
    this.categoryId,
    this.defaultPrice,
    this.isOffer,
    this.orderSerial,
    this.count,
    this.posTypes,
    this.sizes,
    this.offersItems,
    this.isTobaccoTax,
    this.itemTypeId,
  });

  factory PosFullItemData.fromJson(Map<String, dynamic> json) =>
      _$PosFullItemDataFromJson(json);

  Map<String, dynamic> toJson() => _$PosFullItemDataToJson(this);
}

@JsonSerializable()
class PosFullItemSize {
  final int? variantId;
  final int? sizeId;
  final String? sizeNameAr;
  final String? sizeNameEn;
  final double? price;
  final bool? isActive;
  final List<dynamic>? discounts;

  const PosFullItemSize({
    this.variantId,
    this.sizeId,
    this.sizeNameAr,
    this.sizeNameEn,
    this.price,
    this.isActive,
    this.discounts,
  });

  factory PosFullItemSize.fromJson(Map<String, dynamic> json) =>
      _$PosFullItemSizeFromJson(json);

  Map<String, dynamic> toJson() => _$PosFullItemSizeToJson(this);
}

@JsonSerializable()
class RestoredClient {
  final int? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;

  const RestoredClient({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
  });

  factory RestoredClient.fromJson(Map<String, dynamic> json) =>
      _$RestoredClientFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredClientToJson(this);
}

@JsonSerializable()
class RestoredCasher {
  final int? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;

  const RestoredCasher({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
  });

  factory RestoredCasher.fromJson(Map<String, dynamic> json) =>
      _$RestoredCasherFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredCasherToJson(this);
}

@JsonSerializable()
class RestoredWaiter {
  final int? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;

  const RestoredWaiter({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
  });

  factory RestoredWaiter.fromJson(Map<String, dynamic> json) =>
      _$RestoredWaiterFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredWaiterToJson(this);
}

@JsonSerializable()
class RestoredDeliveryCompany {
  final int? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;

  const RestoredDeliveryCompany({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
  });

  factory RestoredDeliveryCompany.fromJson(Map<String, dynamic> json) =>
      _$RestoredDeliveryCompanyFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredDeliveryCompanyToJson(this);
}

@JsonSerializable()
class RestoredDeliveryMan {
  final int? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;

  const RestoredDeliveryMan({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
  });

  factory RestoredDeliveryMan.fromJson(Map<String, dynamic> json) =>
      _$RestoredDeliveryManFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredDeliveryManToJson(this);
}

@JsonSerializable()
class RestoredFoodTable {
  final String? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;
  final double? serviceRatio;

  const RestoredFoodTable({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
    this.serviceRatio,
  });

  factory RestoredFoodTable.fromJson(Map<String, dynamic> json) =>
      _$RestoredFoodTableFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredFoodTableToJson(this);
}

@JsonSerializable()
class RestoredInvoiceItem {
  final int? transactionId;
  final int? parentTransactionId;

  final int? itemId;
  final String? itemArabicName;
  final String? itemLatinName;
  final String? itemImagePath;

  final int? sizeId;
  final String? sizeArabicName;
  final String? sizeLatinName;

  final double? quantity;
  final double? price;
  final double? vatRatio;
  final String? notes;
  final String? itemNote;

  final RestoredItemDiscount? itemDiscount;
  final List<RestoredInvoiceAdditive>? additives;

  final RestoredItem? item;
  final RestoredSize? size;

  final dynamic additive;
  final int? foodAdditiveId;
  final bool? isTobaccoTax;
  final double? availableQuantity;
  final int? invoiceDetailsId;
  final double? splitedDiscountValue;
  final int? itemDiscountsId;
  const RestoredInvoiceItem({
    this.transactionId,
    this.parentTransactionId,
    this.itemId,
    this.itemArabicName,
    this.itemLatinName,
    this.itemImagePath,
    this.sizeId,
    this.sizeArabicName,
    this.sizeLatinName,
    this.quantity,
    this.price,
    this.vatRatio,
    this.notes,
    this.itemNote,
    this.itemDiscount,
    this.additives,
    this.item,
    this.size,
    this.additive,
    this.foodAdditiveId,
    this.isTobaccoTax,
    this.availableQuantity,
    this.invoiceDetailsId,
    this.splitedDiscountValue,
    this.itemDiscountsId,
  });

  factory RestoredInvoiceItem.fromJson(Map<String, dynamic> json) =>
      _$RestoredInvoiceItemFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredInvoiceItemToJson(this);
}

@JsonSerializable()
class RestoredItemDiscount {
  final String? id;
  final String? arabicName;
  final String? latinName;
  final int? discountType;
  final int? discountNatural;
  final double? discountValue;
  final bool? isAutomatic;

  const RestoredItemDiscount({
    this.id,
    this.arabicName,
    this.latinName,
    this.discountType,
    this.discountNatural,
    this.discountValue,
    this.isAutomatic,
  });

  factory RestoredItemDiscount.fromJson(Map<String, dynamic> json) =>
      _$RestoredItemDiscountFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredItemDiscountToJson(this);
}

@JsonSerializable()
class RestoredInvoiceAdditive {
  final String? additiveId;
  final String? arabicName;
  final String? latinName;
  final String? imagePath;

  final double? quantity;
  final double? price;
  final double? availableQuantity;

  final RestoredAdditive? additive;

  final int? transactionId;
  final int? parentTransactionId;
  final int? invoiceDetailsId;

  const RestoredInvoiceAdditive({
    this.additiveId,
    this.arabicName,
    this.latinName,
    this.imagePath,
    this.quantity,
    this.price,
    this.availableQuantity,
    this.additive,
    this.transactionId,
    this.parentTransactionId,
    this.invoiceDetailsId,
  });

  factory RestoredInvoiceAdditive.fromJson(Map<String, dynamic> json) =>
      _$RestoredInvoiceAdditiveFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredInvoiceAdditiveToJson(this);
}

@JsonSerializable()
class RestoredAdditive {
  final int? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;

  const RestoredAdditive({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
  });

  factory RestoredAdditive.fromJson(Map<String, dynamic> json) =>
      _$RestoredAdditiveFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredAdditiveToJson(this);
}

@JsonSerializable()
class RestoredItem {
  final int? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;

  const RestoredItem({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
  });

  factory RestoredItem.fromJson(Map<String, dynamic> json) =>
      _$RestoredItemFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredItemToJson(this);
}

@JsonSerializable()
class RestoredSize {
  final int? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;

  const RestoredSize({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
  });

  factory RestoredSize.fromJson(Map<String, dynamic> json) =>
      _$RestoredSizeFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredSizeToJson(this);
}

@JsonSerializable()
class RestoredInvoicePayment {
  final int? paymentMethodId;
  final String? arabicName;
  final String? latinName;
  final double? amount;
  final RestoredPaymentMethod? paymentMethod;

  const RestoredInvoicePayment({
    this.paymentMethodId,
    this.arabicName,
    this.latinName,
    this.amount,
    this.paymentMethod,
  });

  factory RestoredInvoicePayment.fromJson(Map<String, dynamic> json) =>
      _$RestoredInvoicePaymentFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredInvoicePaymentToJson(this);
}

@JsonSerializable()
class RestoredPaymentMethod {
  final int? id;
  final String? arabicName;
  final String? latinName;
  final double? price;
  final int? categoryId;
  final int? transactionId;
  final int? parentTransactionId;
  final String? imagePath;
  final int? invoiceDetailsId;
  final double? vatRatio;
  final int? itemTypeId;

  const RestoredPaymentMethod({
    this.id,
    this.arabicName,
    this.latinName,
    this.price,
    this.categoryId,
    this.transactionId,
    this.parentTransactionId,
    this.imagePath,
    this.invoiceDetailsId,
    this.vatRatio,
    this.itemTypeId,
  });

  factory RestoredPaymentMethod.fromJson(Map<String, dynamic> json) =>
      _$RestoredPaymentMethodFromJson(json);

  Map<String, dynamic> toJson() => _$RestoredPaymentMethodToJson(this);
}

int _returnTypeToJson(ReturnType type) => type.value;
int? typeDiscountAppliedToJson(TypeDiscountApplied? value) => value?.value;
