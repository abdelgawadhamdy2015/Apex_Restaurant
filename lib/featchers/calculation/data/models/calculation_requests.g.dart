// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calculation_requests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpenNewCartRequest _$OpenNewCartRequestFromJson(Map<String, dynamic> json) =>
    OpenNewCartRequest(
      empId: (json['empId'] as num).toInt(),
      companyName: json['CompanyName'] as String,
      priceIncludeVAT: json['priceIncludeVAT'] as bool,
      applyVAT: json['ApplyVAT'] as bool,
      vatRatio: (json['VatRatio'] as num).toDouble(),
      applyTobaccoTax: json['ApplyTobbacoTax'] as bool,
      systemApplyDiscount: json['SystemApplyDiscount'] as bool,
      userCanAddDiscount: json['UserCanAddDiscount'] as bool,
      decimalCount: (json['DecimalCount'] as num).toInt(),
    );

Map<String, dynamic> _$OpenNewCartRequestToJson(OpenNewCartRequest instance) =>
    <String, dynamic>{
      'empId': instance.empId,
      'CompanyName': instance.companyName,
      'priceIncludeVAT': instance.priceIncludeVAT,
      'ApplyVAT': instance.applyVAT,
      'VatRatio': instance.vatRatio,
      'ApplyTobbacoTax': instance.applyTobaccoTax,
      'SystemApplyDiscount': instance.systemApplyDiscount,
      'UserCanAddDiscount': instance.userCanAddDiscount,
      'DecimalCount': instance.decimalCount,
    };

AddCalculationItemRequest _$AddCalculationItemRequestFromJson(
  Map<String, dynamic> json,
) => AddCalculationItemRequest(
  cartId: json['CartID'] as String,
  itemId: (json['itemID'] as num).toInt(),
  quantity: (json['qty'] as num).toDouble(),
  unitPrice: (json['unitPrice'] as num).toDouble(),
  vatRatio: (json['VATRatio'] as num).toDouble(),
  itemDiscount: (json['itemDiscount'] as num).toDouble(),
  minimumCharge: (json['minimumCharge'] as num).toDouble(),
  maximumDiscount: (json['MaximumDiscount'] as num).toDouble(),
  isAutoDiscount: json['isAutoDiscount'] as bool,
  itemTypeId: (json['itemTypeId'] as num).toInt(),
  isTobacco: json['isTobacco'] as bool,
  transactionId: json['TransactionID'] as String,
  parentTransactionId: json['ParentTransactionID'] as String?,
  discountNatural: (json['discountNatural'] as num).toInt(),
);

Map<String, dynamic> _$AddCalculationItemRequestToJson(
  AddCalculationItemRequest instance,
) => <String, dynamic>{
  'CartID': instance.cartId,
  'itemID': instance.itemId,
  'qty': instance.quantity,
  'unitPrice': instance.unitPrice,
  'VATRatio': instance.vatRatio,
  'discountNatural': instance.discountNatural,
  'itemDiscount': instance.itemDiscount,
  'minimumCharge': instance.minimumCharge,
  'MaximumDiscount': instance.maximumDiscount,
  'isAutoDiscount': instance.isAutoDiscount,
  'itemTypeId': instance.itemTypeId,
  'isTobacco': instance.isTobacco,
  'TransactionID': instance.transactionId,
  'ParentTransactionID': ?instance.parentTransactionId,
};

EditCalculationItemRequest _$EditCalculationItemRequestFromJson(
  Map<String, dynamic> json,
) => EditCalculationItemRequest(
  cartId: json['CartID'] as String,
  transactionId: json['TransID'] as String,
  quantity: (json['qty'] as num).toDouble(),
  unitPrice: (json['unitPrice'] as num).toDouble(),
  vatRatio: (json['VATRatio'] as num).toDouble(),
  itemDiscount: (json['itemDiscount'] as num).toDouble(),
  minimumCharge: (json['minimumCharge'] as num).toDouble(),
  maximumDiscount: (json['MaximumDiscount'] as num).toDouble(),
  isAutoDiscount: json['isAutoDiscount'] as bool,
  discountNatural: (json['discountNatural'] as num).toInt(),
);

Map<String, dynamic> _$EditCalculationItemRequestToJson(
  EditCalculationItemRequest instance,
) => <String, dynamic>{
  'CartID': instance.cartId,
  'TransID': instance.transactionId,
  'qty': instance.quantity,
  'unitPrice': instance.unitPrice,
  'VATRatio': instance.vatRatio,
  'itemDiscount': instance.itemDiscount,
  'discountNatural': instance.discountNatural,
  'minimumCharge': instance.minimumCharge,
  'MaximumDiscount': instance.maximumDiscount,
  'isAutoDiscount': instance.isAutoDiscount,
};

RemoveItemRequest _$RemoveItemRequestFromJson(Map<String, dynamic> json) =>
    RemoveItemRequest(
      cartId: json['CartID'] as String,
      transactionId: json['TransID'] as String,
    );

Map<String, dynamic> _$RemoveItemRequestToJson(RemoveItemRequest instance) =>
    <String, dynamic>{
      'CartID': instance.cartId,
      'TransID': instance.transactionId,
    };

SetPosTypeRequest _$SetPosTypeRequestFromJson(Map<String, dynamic> json) =>
    SetPosTypeRequest(
      cartId: json['CartID'] as String,
      posType: (json['posType'] as num).toInt(),
      serviceValue: (json['ServiceValue'] as num).toDouble(),
    );

Map<String, dynamic> _$SetPosTypeRequestToJson(SetPosTypeRequest instance) =>
    <String, dynamic>{
      'CartID': instance.cartId,
      'posType': instance.posType,
      'ServiceValue': instance.serviceValue,
    };

AddVoucherRequest _$AddVoucherRequestFromJson(Map<String, dynamic> json) =>
    AddVoucherRequest(
      cartId: json['CartID'] as String,
      code: json['VoucherCode'] as String,
      discountNatural: (json['DiscountNatural'] as num).toInt(),
      discountValue: (json['DiscountValue'] as num).toDouble(),
      minimumCharge: (json['MinimumCharge'] as num?)?.toDouble() ?? 0,
      maximumDiscount: (json['MaximumDiscount'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$AddVoucherRequestToJson(AddVoucherRequest instance) =>
    <String, dynamic>{
      'CartID': instance.cartId,
      'VoucherCode': instance.code,
      'DiscountNatural': instance.discountNatural,
      'DiscountValue': instance.discountValue,
      'MinimumCharge': instance.minimumCharge,
      'MaximumDiscount': instance.maximumDiscount,
    };

SetDiscountOnTotalRequest _$SetDiscountOnTotalRequestFromJson(
  Map<String, dynamic> json,
) => SetDiscountOnTotalRequest(
  cartId: json['CartID'] as String,
  discountNatural: (json['DiscountNatural'] as num).toInt(),
  discountValue: (json['DiscountValue'] as num).toDouble(),
  isAutoDiscount: json['isAutoDiscount'] as bool? ?? false,
  minimumCharge: (json['minimumCharge'] as num?)?.toDouble() ?? 0,
  maximumDiscount: (json['MaximumDiscount'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$SetDiscountOnTotalRequestToJson(
  SetDiscountOnTotalRequest instance,
) => <String, dynamic>{
  'CartID': instance.cartId,
  'DiscountNatural': instance.discountNatural,
  'DiscountValue': instance.discountValue,
  'isAutoDiscount': instance.isAutoDiscount,
  'minimumCharge': instance.minimumCharge,
  'MaximumDiscount': instance.maximumDiscount,
};

EditListOfItemsRequest _$EditListOfItemsRequestFromJson(
  Map<String, dynamic> json,
) => EditListOfItemsRequest(
  cardId: json['cardId'] as String,
  items: (json['items'] as List<dynamic>)
      .map(
        (e) => EditItemOfListCalculationRequest.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
);

Map<String, dynamic> _$EditListOfItemsRequestToJson(
  EditListOfItemsRequest instance,
) => <String, dynamic>{'cardId': instance.cardId, 'items': instance.items};

EditItemOfListCalculationRequest _$EditItemOfListCalculationRequestFromJson(
  Map<String, dynamic> json,
) => EditItemOfListCalculationRequest(
  itemId: (json['ItemId'] as num).toInt(),
  transactionId: json['TransactionID'] as String,
  qty: (json['qty'] as num).toDouble(),
  unitPrice: (json['unitPrice'] as num).toDouble(),
  vatRatio: (json['VATRatio'] as num).toDouble(),
  isTobacco: json['isTobacco'] as bool,
  additives: json['Additives'] as List<dynamic>? ?? const [],
  discountOnItem: DiscountOnItemRequest.fromJson(
    json['DiscountOnItem'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$EditItemOfListCalculationRequestToJson(
  EditItemOfListCalculationRequest instance,
) => <String, dynamic>{
  'ItemId': instance.itemId,
  'TransactionID': instance.transactionId,
  'qty': instance.qty,
  'unitPrice': instance.unitPrice,
  'VATRatio': instance.vatRatio,
  'isTobacco': instance.isTobacco,
  'Additives': instance.additives,
  'DiscountOnItem': instance.discountOnItem.toJson(),
};

DiscountOnItemRequest _$DiscountOnItemRequestFromJson(
  Map<String, dynamic> json,
) => DiscountOnItemRequest(
  discountNatural: (json['discountNatural'] as num).toInt(),
  discountValue: (json['DiscountValue'] as num).toDouble(),
  isAutoDiscount: json['isAutoDiscount'] as bool,
  minimumCharge: (json['MinimumCharge'] as num).toDouble(),
  maximumDiscount: (json['MaximumDiscount'] as num).toDouble(),
);

Map<String, dynamic> _$DiscountOnItemRequestToJson(
  DiscountOnItemRequest instance,
) => <String, dynamic>{
  'discountNatural': instance.discountNatural,
  'DiscountValue': instance.discountValue,
  'isAutoDiscount': instance.isAutoDiscount,
  'MinimumCharge': instance.minimumCharge,
  'MaximumDiscount': instance.maximumDiscount,
};

CalculationItemModel _$CalculationItemModelFromJson(
  Map<String, dynamic> json,
) => CalculationItemModel(
  itemId: (json['itemID'] as num).toInt(),
  quantity: (json['qty'] as num).toDouble(),
  unitPrice: (json['unitPrice'] as num).toDouble(),
  vatRatio: (json['VATRatio'] as num).toDouble(),
  discountOnItem: ItemDiscountModel.fromJson(
    json['DiscountOnItem'] as Map<String, dynamic>,
  ),
  itemTypeId: (json['itemTypeId'] as num).toInt(),
  isTobacco: json['isTobacco'] as bool,
  transactionId: json['TransactionID'] as String,
  parentTransactionId: json['ParentTransactionID'] as String,
  itemDiscountValue: (json['itemDiscountValue'] as num).toDouble(),
  vatValue: (json['VATValue'] as num).toDouble(),
  spDiscount: (json['SpDiscount'] as num).toDouble(),
  tobaccoTaxValue: (json['tobaccoTaxValue'] as num).toDouble(),
  name: json['Name'] as String,
);

Map<String, dynamic> _$CalculationItemModelToJson(
  CalculationItemModel instance,
) => <String, dynamic>{
  'itemID': instance.itemId,
  'qty': instance.quantity,
  'unitPrice': instance.unitPrice,
  'VATRatio': instance.vatRatio,
  'DiscountOnItem': instance.discountOnItem.toJson(),
  'itemTypeId': instance.itemTypeId,
  'isTobacco': instance.isTobacco,
  'TransactionID': instance.transactionId,
  'ParentTransactionID': instance.parentTransactionId,
  'itemDiscountValue': instance.itemDiscountValue,
  'VATValue': instance.vatValue,
  'SpDiscount': instance.spDiscount,
  'tobaccoTaxValue': instance.tobaccoTaxValue,
  'Name': instance.name,
};

ItemDiscountModel _$ItemDiscountModelFromJson(Map<String, dynamic> json) =>
    ItemDiscountModel(
      discountValue: (json['discountValue'] as num).toDouble(),
      isAutoDiscount: json['isAutoDiscount'] as bool,
      discountNatural: (json['discountNatural'] as num).toInt(),
      minimumCharge: (json['minimumCharge'] as num).toDouble(),
      maximumDiscount: (json['maximumDiscount'] as num).toDouble(),
    );

Map<String, dynamic> _$ItemDiscountModelToJson(ItemDiscountModel instance) =>
    <String, dynamic>{
      'discountValue': instance.discountValue,
      'isAutoDiscount': instance.isAutoDiscount,
      'discountNatural': instance.discountNatural,
      'minimumCharge': instance.minimumCharge,
      'maximumDiscount': instance.maximumDiscount,
    };
