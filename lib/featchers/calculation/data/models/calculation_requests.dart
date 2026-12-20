import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

part 'calculation_requests.g.dart';

@JsonSerializable()
class OpenNewCartRequest {
  @JsonKey(name: 'empId')
  final int empId;

  @JsonKey(name: 'CompanyName')
  final String companyName;

  @JsonKey(name: 'priceIncludeVAT')
  final bool priceIncludeVAT;

  @JsonKey(name: 'ApplyVAT')
  final bool applyVAT;

  @JsonKey(name: 'VatRatio')
  final double vatRatio;

  @JsonKey(name: 'ApplyTobbacoTax')
  final bool applyTobaccoTax;

  @JsonKey(name: 'SystemApplyDiscount')
  final bool systemApplyDiscount;

  @JsonKey(name: 'UserCanAddDiscount')
  final bool userCanAddDiscount;

  @JsonKey(name: 'DecimalCount')
  final int decimalCount;

  const OpenNewCartRequest({
    required this.empId,
    required this.companyName,
    required this.priceIncludeVAT,
    required this.applyVAT,
    required this.vatRatio,
    required this.applyTobaccoTax,
    required this.systemApplyDiscount,
    required this.userCanAddDiscount,
    required this.decimalCount,
  });

  factory OpenNewCartRequest.fromJson(Map<String, dynamic> json) =>
      _$OpenNewCartRequestFromJson(json);

  Map<String, dynamic> toJson() => _$OpenNewCartRequestToJson(this);

  Map<String, dynamic> toQuery() => toJson();
}

@JsonSerializable()
class AddCalculationItemRequest {
  @JsonKey(name: 'CartID')
  final String cartId;

  @JsonKey(name: 'itemID')
  final int itemId;

  @JsonKey(name: 'qty')
  final double quantity;

  @JsonKey(name: 'unitPrice')
  final double unitPrice;

  @JsonKey(name: 'VATRatio')
  final double vatRatio;

  @JsonKey(name: 'discountNatural')
  final int discountNatural;

  @JsonKey(name: 'itemDiscount')
  final double itemDiscount;

  @JsonKey(name: 'minimumCharge')
  final double minimumCharge;

  @JsonKey(name: 'MaximumDiscount')
  final double maximumDiscount;

  @JsonKey(name: 'isAutoDiscount')
  final bool isAutoDiscount;

  @JsonKey(name: 'itemTypeId')
  final int itemTypeId;

  @JsonKey(name: 'isTobacco')
  final bool isTobacco;

  @JsonKey(name: 'TransactionID')
  final String transactionId;

  @JsonKey(name: 'ParentTransactionID', includeIfNull: false)
  final String? parentTransactionId;

  const AddCalculationItemRequest({
    required this.cartId,
    required this.itemId,
    required this.quantity,
    required this.unitPrice,
    required this.vatRatio,
    required this.itemDiscount,
    required this.minimumCharge,
    required this.maximumDiscount,
    required this.isAutoDiscount,
    required this.itemTypeId,
    required this.isTobacco,
    required this.transactionId,
    this.parentTransactionId,
    required this.discountNatural,
  });

  factory AddCalculationItemRequest.fromJson(Map<String, dynamic> json) =>
      _$AddCalculationItemRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AddCalculationItemRequestToJson(this);

  Map<String, dynamic> toQuery() {
    final query = toJson();

    if (parentTransactionId == null || parentTransactionId!.isEmpty) {
      query.remove('ParentTransactionID');
    }

    return query;
  }

  CalculationItemModel toListItem() => CalculationItemModel(
    itemId: itemId,
    quantity: quantity,
    unitPrice: unitPrice,
    vatRatio: vatRatio,
    discountOnItem: ItemDiscountModel(
      discountValue: itemDiscount,
      isAutoDiscount: isAutoDiscount,
      discountNatural: discountNatural,
      minimumCharge: minimumCharge,
      maximumDiscount: maximumDiscount,
    ),
    itemTypeId: itemTypeId,
    isTobacco: isTobacco,
    transactionId: transactionId,
    parentTransactionId: parentTransactionId ?? '',
    itemDiscountValue: 0,
    vatValue: 0,
    spDiscount: 0,
    tobaccoTaxValue: 0,
    name: '',
  );
}

@JsonSerializable()
class EditCalculationItemRequest {
  @JsonKey(name: 'CartID')
  final String cartId;

  @JsonKey(name: 'TransID')
  final String transactionId;

  @JsonKey(name: 'qty')
  final double quantity;

  @JsonKey(name: 'unitPrice')
  final double unitPrice;

  @JsonKey(name: 'VATRatio')
  final double vatRatio;

  @JsonKey(name: 'itemDiscount')
  final double itemDiscount;

  @JsonKey(name: 'discountNatural')
  final int discountNatural;

  @JsonKey(name: 'minimumCharge')
  final double minimumCharge;

  @JsonKey(name: 'MaximumDiscount')
  final double maximumDiscount;

  @JsonKey(name: 'isAutoDiscount')
  final bool isAutoDiscount;

  const EditCalculationItemRequest({
    required this.cartId,
    required this.transactionId,
    required this.quantity,
    required this.unitPrice,
    required this.vatRatio,
    required this.itemDiscount,
    required this.minimumCharge,
    required this.maximumDiscount,
    required this.isAutoDiscount,
    required this.discountNatural,
  });

  factory EditCalculationItemRequest.fromJson(Map<String, dynamic> json) =>
      _$EditCalculationItemRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EditCalculationItemRequestToJson(this);

  Map<String, dynamic> toQuery() => toJson();
}

@JsonSerializable()
class RemoveItemRequest {
  @JsonKey(name: 'CartID')
  final String cartId;

  @JsonKey(name: 'TransID')
  final String transactionId;

  const RemoveItemRequest({required this.cartId, required this.transactionId});

  factory RemoveItemRequest.fromJson(Map<String, dynamic> json) =>
      _$RemoveItemRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RemoveItemRequestToJson(this);

  Map<String, dynamic> toQuery() => toJson();
}

@JsonSerializable()
class SetPosTypeRequest {
  @JsonKey(name: 'CartID')
  final String cartId;

  @JsonKey(name: 'posType')
  final int posType;

  @JsonKey(name: 'ServiceValue')
  final double serviceValue;

  const SetPosTypeRequest({
    required this.cartId,
    required this.posType,
    required this.serviceValue,
  });

  factory SetPosTypeRequest.fromJson(Map<String, dynamic> json) =>
      _$SetPosTypeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SetPosTypeRequestToJson(this);

  Map<String, dynamic> toQuery() => toJson();
}

@JsonSerializable()
class AddVoucherRequest {
  @JsonKey(name: 'CartID')
  final String cartId;

  @JsonKey(name: 'VoucherCode')
  final String code;

  @JsonKey(name: 'DiscountNatural')
  final int discountNatural;

  @JsonKey(name: 'DiscountValue')
  final double discountValue;

  @JsonKey(name: 'MinimumCharge')
  final double minimumCharge;

  @JsonKey(name: 'MaximumDiscount')
  final double maximumDiscount;

  const AddVoucherRequest({
    required this.cartId,
    required this.code,
    required this.discountNatural,
    required this.discountValue,
    this.minimumCharge = 0,
    this.maximumDiscount = 0,
  });

  factory AddVoucherRequest.fromJson(Map<String, dynamic> json) =>
      _$AddVoucherRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AddVoucherRequestToJson(this);

  Map<String, dynamic> toQuery() => toJson();
}

@JsonSerializable()
class SetDiscountOnTotalRequest {
  @JsonKey(name: 'CartID')
  final String cartId;

  @JsonKey(name: 'DiscountNatural')
  final int discountNatural;

  @JsonKey(name: 'DiscountValue')
  final double discountValue;

  @JsonKey(name: 'isAutoDiscount')
  final bool isAutoDiscount;

  @JsonKey(name: 'minimumCharge')
  final double minimumCharge;

  @JsonKey(name: 'MaximumDiscount')
  final double maximumDiscount;

  const SetDiscountOnTotalRequest({
    required this.cartId,
    required this.discountNatural,
    required this.discountValue,
    this.isAutoDiscount = false,
    this.minimumCharge = 0,
    this.maximumDiscount = 0,
  });

  factory SetDiscountOnTotalRequest.fromJson(Map<String, dynamic> json) =>
      _$SetDiscountOnTotalRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SetDiscountOnTotalRequestToJson(this);

  Map<String, dynamic> toQuery() => toJson();
}

@JsonSerializable()
class EditListOfItemsRequest {
  final String cardId;
  final List<EditItemOfListCalculationRequest> items;

  const EditListOfItemsRequest({required this.cardId, required this.items});

  factory EditListOfItemsRequest.fromJson(Map<String, dynamic> json) =>
      _$EditListOfItemsRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EditListOfItemsRequestToJson(this);

  Map<String, dynamic> toQuery() => {
    'CartID': cardId,
    'Items': jsonEncode(items.map((item) => item.toJson()).toList()),
  };
}

@JsonSerializable(explicitToJson: true)
class EditItemOfListCalculationRequest {
  @JsonKey(name: 'ItemId')
  final int itemId;

  @JsonKey(name: 'TransactionID')
  final String transactionId;

  @JsonKey(name: 'qty')
  final double qty;

  @JsonKey(name: 'unitPrice')
  final double unitPrice;

  @JsonKey(name: 'VATRatio')
  final double vatRatio;

  @JsonKey(name: 'isTobacco')
  final bool isTobacco;

  @JsonKey(name: 'Additives')
  final List<dynamic> additives;

  @JsonKey(name: 'DiscountOnItem')
  final DiscountOnItemRequest discountOnItem;

  const EditItemOfListCalculationRequest({
    required this.itemId,
    required this.transactionId,
    required this.qty,
    required this.unitPrice,
    required this.vatRatio,
    required this.isTobacco,
    this.additives = const [],
    required this.discountOnItem,
  });

  factory EditItemOfListCalculationRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$EditItemOfListCalculationRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$EditItemOfListCalculationRequestToJson(this);
}

@JsonSerializable()
class DiscountOnItemRequest {
  @JsonKey(name: 'discountNatural')
  final int discountNatural;

  @JsonKey(name: 'DiscountValue')
  final double discountValue;

  @JsonKey(name: 'isAutoDiscount')
  final bool isAutoDiscount;

  @JsonKey(name: 'MinimumCharge')
  final double minimumCharge;

  @JsonKey(name: 'MaximumDiscount')
  final double maximumDiscount;

  const DiscountOnItemRequest({
    required this.discountNatural,
    required this.discountValue,
    required this.isAutoDiscount,
    required this.minimumCharge,
    required this.maximumDiscount,
  });

  factory DiscountOnItemRequest.fromJson(Map<String, dynamic> json) =>
      _$DiscountOnItemRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DiscountOnItemRequestToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CalculationItemModel {
  @JsonKey(name: 'itemID')
  final int itemId;

  @JsonKey(name: 'qty')
  final double quantity;

  @JsonKey(name: 'unitPrice')
  final double unitPrice;

  @JsonKey(name: 'VATRatio')
  final double vatRatio;

  @JsonKey(name: 'DiscountOnItem')
  final ItemDiscountModel discountOnItem;

  @JsonKey(name: 'itemTypeId')
  final int itemTypeId;

  @JsonKey(name: 'isTobacco')
  final bool isTobacco;

  @JsonKey(name: 'TransactionID')
  final String transactionId;

  @JsonKey(name: 'ParentTransactionID')
  final String parentTransactionId;

  @JsonKey(name: 'itemDiscountValue')
  final double itemDiscountValue;

  @JsonKey(name: 'VATValue')
  final double vatValue;

  @JsonKey(name: 'SpDiscount')
  final double spDiscount;

  @JsonKey(name: 'tobaccoTaxValue')
  final double tobaccoTaxValue;

  @JsonKey(name: 'Name')
  final String name;

  const CalculationItemModel({
    required this.itemId,
    required this.quantity,
    required this.unitPrice,
    required this.vatRatio,
    required this.discountOnItem,
    required this.itemTypeId,
    required this.isTobacco,
    required this.transactionId,
    required this.parentTransactionId,
    required this.itemDiscountValue,
    required this.vatValue,
    required this.spDiscount,
    required this.tobaccoTaxValue,
    required this.name,
  });

  factory CalculationItemModel.fromJson(Map<String, dynamic> json) =>
      _$CalculationItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$CalculationItemModelToJson(this);
}

@JsonSerializable()
class ItemDiscountModel {
  @JsonKey(name: 'discountValue')
  final double discountValue;

  @JsonKey(name: 'isAutoDiscount')
  final bool isAutoDiscount;

  @JsonKey(name: 'discountNatural')
  final int discountNatural;

  @JsonKey(name: 'minimumCharge')
  final double minimumCharge;

  @JsonKey(name: 'maximumDiscount')
  final double maximumDiscount;

  const ItemDiscountModel({
    required this.discountValue,
    required this.isAutoDiscount,
    required this.discountNatural,
    required this.minimumCharge,
    required this.maximumDiscount,
  });

  factory ItemDiscountModel.fromJson(Map<String, dynamic> json) =>
      _$ItemDiscountModelFromJson(json);

  Map<String, dynamic> toJson() => _$ItemDiscountModelToJson(this);

  Map<String, dynamic> toMap() => toJson();
}
