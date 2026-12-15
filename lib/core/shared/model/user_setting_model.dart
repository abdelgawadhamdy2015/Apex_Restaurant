import 'package:json_annotation/json_annotation.dart';

part 'user_setting_model.g.dart';

@JsonSerializable(explicitToJson: true)
class UserSettingModel {
  final int settingId;
  final UserSettings settings;
  final List<UserSettingOption> stores;
  final List<UserSettingOption> banks;
  final List<UserSettingOption> safes;

  @JsonKey(name: 'transfferedStores')
  final List<UserSettingOption> transferredStores;

  final RestaurantSettings restaurantSettings;

  const UserSettingModel({
    required this.settingId,
    required this.settings,
    required this.stores,
    required this.banks,
    required this.safes,
    required this.transferredStores,
    required this.restaurantSettings,
  });

  factory UserSettingModel.fromJson(Map<String, dynamic> json) =>
      _$UserSettingModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserSettingModelToJson(this);
}

// -----------------------------------------------------------------------------
// Settings
// -----------------------------------------------------------------------------

@JsonSerializable()
class UserSettings {
  final PosOtherSettings posOtherSettings;
  final SalesOtherSettings salesOtherSettings;
  final PurchasesOtherSettings purchasesOtherSettings;
  final GeneralOtherSettings generalOtherSettings;
  final BranchOtherSettings branchOtherSettings;
  final AttendanceSettings attnedLeaving;

  const UserSettings({
    required this.posOtherSettings,
    required this.salesOtherSettings,
    required this.purchasesOtherSettings,
    required this.generalOtherSettings,
    required this.branchOtherSettings,
    required this.attnedLeaving,
  });

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$UserSettingsToJson(this);
}

// -----------------------------------------------------------------------------
// POS Settings
// -----------------------------------------------------------------------------

@JsonSerializable()
class PosOtherSettings {
  final bool posAddDiscount;
  final bool posAllowCreditSales;
  final bool posEditOtherPersonsInv;
  final bool posShowOtherPersonsInv;
  final bool posShowReportsOfOtherPersons;
  final bool posCashPayment;
  final bool posNetPayment;
  final bool posOtherPayment;
  final bool canShowAllPOSSessions;
  final bool allowCloseCloudPOSSession;
  final int defaultPosType;
  final bool allowMakeCashTransaction;
  final bool allowClosingCustody;
  final bool preventSessionClosingBeforeCustodyClosing;

  const PosOtherSettings({
    required this.posAddDiscount,
    required this.posAllowCreditSales,
    required this.posEditOtherPersonsInv,
    required this.posShowOtherPersonsInv,
    required this.posShowReportsOfOtherPersons,
    required this.posCashPayment,
    required this.posNetPayment,
    required this.posOtherPayment,
    required this.canShowAllPOSSessions,
    required this.allowCloseCloudPOSSession,
    required this.defaultPosType,
    required this.allowMakeCashTransaction,
    required this.allowClosingCustody,
    required this.preventSessionClosingBeforeCustodyClosing,
  });

  factory PosOtherSettings.fromJson(Map<String, dynamic> json) =>
      _$PosOtherSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$PosOtherSettingsToJson(this);
}

// -----------------------------------------------------------------------------
// Sales Settings
// -----------------------------------------------------------------------------

@JsonSerializable()
class SalesOtherSettings {
  final bool salesAddDiscount;
  final bool salesAllowCreditSales;
  final bool salesEditOtherPersonsInv;
  final bool salesShowOtherPersonsInv;
  final bool salesShowReportsOfOtherPersons;
  final bool salesCashPayment;
  final bool salesNetPayment;
  final bool salesOtherPayment;
  final bool allowPrintBarcode;
  final bool salesShowBalanceOfPerson;
  final bool salesShowAllPersonBalance;
  final bool salesShowDebitorPersonBalance;

  @JsonKey(name: 'salesShowCreditorPersonBaalance')
  final bool salesShowCreditorPersonBalance;

  final bool salesPaymentFromInsideInvoice;

  const SalesOtherSettings({
    required this.salesAddDiscount,
    required this.salesAllowCreditSales,
    required this.salesEditOtherPersonsInv,
    required this.salesShowOtherPersonsInv,
    required this.salesShowReportsOfOtherPersons,
    required this.salesCashPayment,
    required this.salesNetPayment,
    required this.salesOtherPayment,
    required this.allowPrintBarcode,
    required this.salesShowBalanceOfPerson,
    required this.salesShowAllPersonBalance,
    required this.salesShowDebitorPersonBalance,
    required this.salesShowCreditorPersonBalance,
    required this.salesPaymentFromInsideInvoice,
  });

  factory SalesOtherSettings.fromJson(Map<String, dynamic> json) =>
      _$SalesOtherSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$SalesOtherSettingsToJson(this);
}

// -----------------------------------------------------------------------------
// Purchases Settings
// -----------------------------------------------------------------------------

@JsonSerializable()
class PurchasesOtherSettings {
  final bool purchasesAddDiscount;
  final bool purchasesAllowCreditSales;
  final bool purchasesEditOtherPersonsInv;
  final bool purchasesShowOtherPersonsInv;
  final bool purchasesShowReportsOfOtherPersons;
  final bool purchaseShowBalanceOfPerson;
  final bool purchaseShowAllPersonBalance;
  final bool purchaseShowDebitorPersonBalance;

  @JsonKey(name: 'purchaseShowCreditorPersonBaalance')
  final bool purchaseShowCreditorPersonBalance;

  final bool purchasesPaymentFromInsideInvoice;

  @JsonKey(name: 'purchasesallowEdidJournalEntry')
  final bool purchasesAllowEditJournalEntry;

  @JsonKey(name: 'wov_PurchasesallowEdidJournalEntry')
  final bool wovPurchasesAllowEditJournalEntry;

  const PurchasesOtherSettings({
    required this.purchasesAddDiscount,
    required this.purchasesAllowCreditSales,
    required this.purchasesEditOtherPersonsInv,
    required this.purchasesShowOtherPersonsInv,
    required this.purchasesShowReportsOfOtherPersons,
    required this.purchaseShowBalanceOfPerson,
    required this.purchaseShowAllPersonBalance,
    required this.purchaseShowDebitorPersonBalance,
    required this.purchaseShowCreditorPersonBalance,
    required this.purchasesPaymentFromInsideInvoice,
    required this.purchasesAllowEditJournalEntry,
    required this.wovPurchasesAllowEditJournalEntry,
  });

  factory PurchasesOtherSettings.fromJson(Map<String, dynamic> json) =>
      _$PurchasesOtherSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$PurchasesOtherSettingsToJson(this);
}

// -----------------------------------------------------------------------------
// General Settings
// -----------------------------------------------------------------------------

@JsonSerializable()
class GeneralOtherSettings {
  final bool showHistory;
  final bool accredditForAllUsers;
  final bool showCustomersOfOtherUsers;
  final bool showOfferPricesOfOtherUser;
  final bool showDashboardForAllUsers;
  final bool collectionReceipts;
  final bool addAttachment;
  final bool showItemBalanceInStores;
  final bool addDeleteNoteforItem;
  final bool addItemNote;
  final bool electonivInvoicesNotificationsPermission;
  final bool allowShowDashboard;
  final bool transferBetweenFinancialYears;

  const GeneralOtherSettings({
    required this.showHistory,
    required this.accredditForAllUsers,
    required this.showCustomersOfOtherUsers,
    required this.showOfferPricesOfOtherUser,
    required this.showDashboardForAllUsers,
    required this.collectionReceipts,
    required this.addAttachment,
    required this.showItemBalanceInStores,
    required this.addDeleteNoteforItem,
    required this.addItemNote,
    required this.electonivInvoicesNotificationsPermission,
    required this.allowShowDashboard,
    required this.transferBetweenFinancialYears,
  });

  factory GeneralOtherSettings.fromJson(Map<String, dynamic> json) =>
      _$GeneralOtherSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$GeneralOtherSettingsToJson(this);
}

// -----------------------------------------------------------------------------
// Branch Settings
// -----------------------------------------------------------------------------

@JsonSerializable()
class BranchOtherSettings {
  final bool showAllBranchesInCustomerInfo;
  final bool showAllBranchesInSuppliersInfo;

  const BranchOtherSettings({
    required this.showAllBranchesInCustomerInfo,
    required this.showAllBranchesInSuppliersInfo,
  });

  factory BranchOtherSettings.fromJson(Map<String, dynamic> json) =>
      _$BranchOtherSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$BranchOtherSettingsToJson(this);
}

// -----------------------------------------------------------------------------
// Attendance Settings
// -----------------------------------------------------------------------------

@JsonSerializable()
class AttendanceSettings {
  final bool showAllEmployees;
  final bool allowLiveStreem;

  const AttendanceSettings({
    required this.showAllEmployees,
    required this.allowLiveStreem,
  });

  factory AttendanceSettings.fromJson(Map<String, dynamic> json) =>
      _$AttendanceSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceSettingsToJson(this);
}

// -----------------------------------------------------------------------------
// Stores / Banks / Safes
// -----------------------------------------------------------------------------

@JsonSerializable()
class UserSettingOption {
  final int id;
  final String arabicName;
  final String latinName;
  final bool isSelected;

  const UserSettingOption({
    required this.id,
    required this.arabicName,
    required this.latinName,
    required this.isSelected,
  });

  factory UserSettingOption.fromJson(Map<String, dynamic> json) =>
      _$UserSettingOptionFromJson(json);

  Map<String, dynamic> toJson() => _$UserSettingOptionToJson(this);
}

// -----------------------------------------------------------------------------
// Restaurant Settings
// -----------------------------------------------------------------------------

@JsonSerializable()
class RestaurantSettings {
  final bool allowTableManagement;
  final bool allowTableOrgnaizing;
  final bool allowTableOrgnaizingForAllUsers;

  const RestaurantSettings({
    required this.allowTableManagement,
    required this.allowTableOrgnaizing,
    required this.allowTableOrgnaizingForAllUsers,
  });

  factory RestaurantSettings.fromJson(Map<String, dynamic> json) =>
      _$RestaurantSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$RestaurantSettingsToJson(this);
}
