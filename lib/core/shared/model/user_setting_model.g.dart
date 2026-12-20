// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_setting_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSettingModel _$UserSettingModelFromJson(Map<String, dynamic> json) =>
    UserSettingModel(
      settingId: (json['settingId'] as num).toInt(),
      settings: UserSettings.fromJson(json['settings'] as Map<String, dynamic>),
      stores: (json['stores'] as List<dynamic>)
          .map((e) => UserSettingOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      banks: (json['banks'] as List<dynamic>)
          .map((e) => UserSettingOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      safes: (json['safes'] as List<dynamic>)
          .map((e) => UserSettingOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      transferredStores: (json['transfferedStores'] as List<dynamic>)
          .map((e) => UserSettingOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      restaurantSettings: RestaurantSettings.fromJson(
        json['restaurantSettings'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$UserSettingModelToJson(UserSettingModel instance) =>
    <String, dynamic>{
      'settingId': instance.settingId,
      'settings': instance.settings.toJson(),
      'stores': instance.stores.map((e) => e.toJson()).toList(),
      'banks': instance.banks.map((e) => e.toJson()).toList(),
      'safes': instance.safes.map((e) => e.toJson()).toList(),
      'transfferedStores': instance.transferredStores
          .map((e) => e.toJson())
          .toList(),
      'restaurantSettings': instance.restaurantSettings.toJson(),
    };

UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) => UserSettings(
  posOtherSettings: PosOtherSettings.fromJson(
    json['posOtherSettings'] as Map<String, dynamic>,
  ),
  salesOtherSettings: SalesOtherSettings.fromJson(
    json['salesOtherSettings'] as Map<String, dynamic>,
  ),
  purchasesOtherSettings: PurchasesOtherSettings.fromJson(
    json['purchasesOtherSettings'] as Map<String, dynamic>,
  ),
  generalOtherSettings: GeneralOtherSettings.fromJson(
    json['generalOtherSettings'] as Map<String, dynamic>,
  ),
  branchOtherSettings: BranchOtherSettings.fromJson(
    json['branchOtherSettings'] as Map<String, dynamic>,
  ),
  attnedLeaving: AttendanceSettings.fromJson(
    json['attnedLeaving'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$UserSettingsToJson(UserSettings instance) =>
    <String, dynamic>{
      'posOtherSettings': instance.posOtherSettings,
      'salesOtherSettings': instance.salesOtherSettings,
      'purchasesOtherSettings': instance.purchasesOtherSettings,
      'generalOtherSettings': instance.generalOtherSettings,
      'branchOtherSettings': instance.branchOtherSettings,
      'attnedLeaving': instance.attnedLeaving,
    };

PosOtherSettings _$PosOtherSettingsFromJson(Map<String, dynamic> json) =>
    PosOtherSettings(
      posAddDiscount: json['posAddDiscount'] as bool,
      posAllowCreditSales: json['posAllowCreditSales'] as bool,
      posEditOtherPersonsInv: json['posEditOtherPersonsInv'] as bool,
      posShowOtherPersonsInv: json['posShowOtherPersonsInv'] as bool,
      posShowReportsOfOtherPersons:
          json['posShowReportsOfOtherPersons'] as bool,
      posCashPayment: json['posCashPayment'] as bool,
      posNetPayment: json['posNetPayment'] as bool,
      posOtherPayment: json['posOtherPayment'] as bool,
      canShowAllPOSSessions: json['canShowAllPOSSessions'] as bool,
      allowCloseCloudPOSSession: json['allowCloseCloudPOSSession'] as bool,
      defaultPosType: (json['defaultPosType'] as num).toInt(),
      allowMakeCashTransaction: json['allowMakeCashTransaction'] as bool,
      allowClosingCustody: json['allowClosingCustody'] as bool,
      preventSessionClosingBeforeCustodyClosing:
          json['preventSessionClosingBeforeCustodyClosing'] as bool,
    );

Map<String, dynamic> _$PosOtherSettingsToJson(PosOtherSettings instance) =>
    <String, dynamic>{
      'posAddDiscount': instance.posAddDiscount,
      'posAllowCreditSales': instance.posAllowCreditSales,
      'posEditOtherPersonsInv': instance.posEditOtherPersonsInv,
      'posShowOtherPersonsInv': instance.posShowOtherPersonsInv,
      'posShowReportsOfOtherPersons': instance.posShowReportsOfOtherPersons,
      'posCashPayment': instance.posCashPayment,
      'posNetPayment': instance.posNetPayment,
      'posOtherPayment': instance.posOtherPayment,
      'canShowAllPOSSessions': instance.canShowAllPOSSessions,
      'allowCloseCloudPOSSession': instance.allowCloseCloudPOSSession,
      'defaultPosType': instance.defaultPosType,
      'allowMakeCashTransaction': instance.allowMakeCashTransaction,
      'allowClosingCustody': instance.allowClosingCustody,
      'preventSessionClosingBeforeCustodyClosing':
          instance.preventSessionClosingBeforeCustodyClosing,
    };

SalesOtherSettings _$SalesOtherSettingsFromJson(
  Map<String, dynamic> json,
) => SalesOtherSettings(
  salesAddDiscount: json['salesAddDiscount'] as bool,
  salesAllowCreditSales: json['salesAllowCreditSales'] as bool,
  salesEditOtherPersonsInv: json['salesEditOtherPersonsInv'] as bool,
  salesShowOtherPersonsInv: json['salesShowOtherPersonsInv'] as bool,
  salesShowReportsOfOtherPersons:
      json['salesShowReportsOfOtherPersons'] as bool,
  salesCashPayment: json['salesCashPayment'] as bool,
  salesNetPayment: json['salesNetPayment'] as bool,
  salesOtherPayment: json['salesOtherPayment'] as bool,
  allowPrintBarcode: json['allowPrintBarcode'] as bool,
  salesShowBalanceOfPerson: json['salesShowBalanceOfPerson'] as bool,
  salesShowAllPersonBalance: json['salesShowAllPersonBalance'] as bool,
  salesShowDebitorPersonBalance: json['salesShowDebitorPersonBalance'] as bool,
  salesShowCreditorPersonBalance:
      json['salesShowCreditorPersonBaalance'] as bool,
  salesPaymentFromInsideInvoice: json['salesPaymentFromInsideInvoice'] as bool,
);

Map<String, dynamic> _$SalesOtherSettingsToJson(
  SalesOtherSettings instance,
) => <String, dynamic>{
  'salesAddDiscount': instance.salesAddDiscount,
  'salesAllowCreditSales': instance.salesAllowCreditSales,
  'salesEditOtherPersonsInv': instance.salesEditOtherPersonsInv,
  'salesShowOtherPersonsInv': instance.salesShowOtherPersonsInv,
  'salesShowReportsOfOtherPersons': instance.salesShowReportsOfOtherPersons,
  'salesCashPayment': instance.salesCashPayment,
  'salesNetPayment': instance.salesNetPayment,
  'salesOtherPayment': instance.salesOtherPayment,
  'allowPrintBarcode': instance.allowPrintBarcode,
  'salesShowBalanceOfPerson': instance.salesShowBalanceOfPerson,
  'salesShowAllPersonBalance': instance.salesShowAllPersonBalance,
  'salesShowDebitorPersonBalance': instance.salesShowDebitorPersonBalance,
  'salesShowCreditorPersonBaalance': instance.salesShowCreditorPersonBalance,
  'salesPaymentFromInsideInvoice': instance.salesPaymentFromInsideInvoice,
};

PurchasesOtherSettings _$PurchasesOtherSettingsFromJson(
  Map<String, dynamic> json,
) => PurchasesOtherSettings(
  purchasesAddDiscount: json['purchasesAddDiscount'] as bool,
  purchasesAllowCreditSales: json['purchasesAllowCreditSales'] as bool,
  purchasesEditOtherPersonsInv: json['purchasesEditOtherPersonsInv'] as bool,
  purchasesShowOtherPersonsInv: json['purchasesShowOtherPersonsInv'] as bool,
  purchasesShowReportsOfOtherPersons:
      json['purchasesShowReportsOfOtherPersons'] as bool,
  purchaseShowBalanceOfPerson: json['purchaseShowBalanceOfPerson'] as bool,
  purchaseShowAllPersonBalance: json['purchaseShowAllPersonBalance'] as bool,
  purchaseShowDebitorPersonBalance:
      json['purchaseShowDebitorPersonBalance'] as bool,
  purchaseShowCreditorPersonBalance:
      json['purchaseShowCreditorPersonBaalance'] as bool,
  purchasesPaymentFromInsideInvoice:
      json['purchasesPaymentFromInsideInvoice'] as bool,
  purchasesAllowEditJournalEntry:
      json['purchasesallowEdidJournalEntry'] as bool,
  wovPurchasesAllowEditJournalEntry:
      json['wov_PurchasesallowEdidJournalEntry'] as bool,
);

Map<String, dynamic> _$PurchasesOtherSettingsToJson(
  PurchasesOtherSettings instance,
) => <String, dynamic>{
  'purchasesAddDiscount': instance.purchasesAddDiscount,
  'purchasesAllowCreditSales': instance.purchasesAllowCreditSales,
  'purchasesEditOtherPersonsInv': instance.purchasesEditOtherPersonsInv,
  'purchasesShowOtherPersonsInv': instance.purchasesShowOtherPersonsInv,
  'purchasesShowReportsOfOtherPersons':
      instance.purchasesShowReportsOfOtherPersons,
  'purchaseShowBalanceOfPerson': instance.purchaseShowBalanceOfPerson,
  'purchaseShowAllPersonBalance': instance.purchaseShowAllPersonBalance,
  'purchaseShowDebitorPersonBalance': instance.purchaseShowDebitorPersonBalance,
  'purchaseShowCreditorPersonBaalance':
      instance.purchaseShowCreditorPersonBalance,
  'purchasesPaymentFromInsideInvoice':
      instance.purchasesPaymentFromInsideInvoice,
  'purchasesallowEdidJournalEntry': instance.purchasesAllowEditJournalEntry,
  'wov_PurchasesallowEdidJournalEntry':
      instance.wovPurchasesAllowEditJournalEntry,
};

GeneralOtherSettings _$GeneralOtherSettingsFromJson(
  Map<String, dynamic> json,
) => GeneralOtherSettings(
  showHistory: json['showHistory'] as bool,
  accredditForAllUsers: json['accredditForAllUsers'] as bool,
  showCustomersOfOtherUsers: json['showCustomersOfOtherUsers'] as bool,
  showOfferPricesOfOtherUser: json['showOfferPricesOfOtherUser'] as bool,
  showDashboardForAllUsers: json['showDashboardForAllUsers'] as bool,
  collectionReceipts: json['collectionReceipts'] as bool,
  addAttachment: json['addAttachment'] as bool,
  showItemBalanceInStores: json['showItemBalanceInStores'] as bool,
  addDeleteNoteforItem: json['addDeleteNoteforItem'] as bool,
  addItemNote: json['addItemNote'] as bool,
  electonivInvoicesNotificationsPermission:
      json['electonivInvoicesNotificationsPermission'] as bool,
  allowShowDashboard: json['allowShowDashboard'] as bool,
  transferBetweenFinancialYears: json['transferBetweenFinancialYears'] as bool,
);

Map<String, dynamic> _$GeneralOtherSettingsToJson(
  GeneralOtherSettings instance,
) => <String, dynamic>{
  'showHistory': instance.showHistory,
  'accredditForAllUsers': instance.accredditForAllUsers,
  'showCustomersOfOtherUsers': instance.showCustomersOfOtherUsers,
  'showOfferPricesOfOtherUser': instance.showOfferPricesOfOtherUser,
  'showDashboardForAllUsers': instance.showDashboardForAllUsers,
  'collectionReceipts': instance.collectionReceipts,
  'addAttachment': instance.addAttachment,
  'showItemBalanceInStores': instance.showItemBalanceInStores,
  'addDeleteNoteforItem': instance.addDeleteNoteforItem,
  'addItemNote': instance.addItemNote,
  'electonivInvoicesNotificationsPermission':
      instance.electonivInvoicesNotificationsPermission,
  'allowShowDashboard': instance.allowShowDashboard,
  'transferBetweenFinancialYears': instance.transferBetweenFinancialYears,
};

BranchOtherSettings _$BranchOtherSettingsFromJson(Map<String, dynamic> json) =>
    BranchOtherSettings(
      showAllBranchesInCustomerInfo:
          json['showAllBranchesInCustomerInfo'] as bool,
      showAllBranchesInSuppliersInfo:
          json['showAllBranchesInSuppliersInfo'] as bool,
    );

Map<String, dynamic> _$BranchOtherSettingsToJson(
  BranchOtherSettings instance,
) => <String, dynamic>{
  'showAllBranchesInCustomerInfo': instance.showAllBranchesInCustomerInfo,
  'showAllBranchesInSuppliersInfo': instance.showAllBranchesInSuppliersInfo,
};

AttendanceSettings _$AttendanceSettingsFromJson(Map<String, dynamic> json) =>
    AttendanceSettings(
      showAllEmployees: json['showAllEmployees'] as bool,
      allowLiveStreem: json['allowLiveStreem'] as bool,
    );

Map<String, dynamic> _$AttendanceSettingsToJson(AttendanceSettings instance) =>
    <String, dynamic>{
      'showAllEmployees': instance.showAllEmployees,
      'allowLiveStreem': instance.allowLiveStreem,
    };

UserSettingOption _$UserSettingOptionFromJson(Map<String, dynamic> json) =>
    UserSettingOption(
      id: (json['id'] as num).toInt(),
      arabicName: json['arabicName'] as String,
      latinName: json['latinName'] as String,
      isSelected: json['isSelected'] as bool,
    );

Map<String, dynamic> _$UserSettingOptionToJson(UserSettingOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'arabicName': instance.arabicName,
      'latinName': instance.latinName,
      'isSelected': instance.isSelected,
    };

RestaurantSettings _$RestaurantSettingsFromJson(Map<String, dynamic> json) =>
    RestaurantSettings(
      allowTableManagement: json['allowTableManagement'] as bool,
      allowTableOrgnaizing: json['allowTableOrgnaizing'] as bool,
      allowTableOrgnaizingForAllUsers:
          json['allowTableOrgnaizingForAllUsers'] as bool,
    );

Map<String, dynamic> _$RestaurantSettingsToJson(
  RestaurantSettings instance,
) => <String, dynamic>{
  'allowTableManagement': instance.allowTableManagement,
  'allowTableOrgnaizing': instance.allowTableOrgnaizing,
  'allowTableOrgnaizingForAllUsers': instance.allowTableOrgnaizingForAllUsers,
};
