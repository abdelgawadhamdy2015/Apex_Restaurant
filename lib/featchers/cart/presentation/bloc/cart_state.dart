import 'package:apex_restaurant/core/shared/model/user_setting_model.dart';
import 'package:apex_restaurant/featchers/calculation/data/models/calculation_requests.dart';
import 'package:apex_restaurant/featchers/calculation/data/models/calculation_result.dart';
import 'package:apex_restaurant/featchers/calculation/data/models/enums/calculation_enums.dart';
import 'package:apex_restaurant/featchers/calculation/data/models/item_line_preview.dart';
import 'package:apex_restaurant/featchers/calculation/domain/return_invoice_calculator.dart';
import 'package:apex_restaurant/featchers/cart/data/models/check_voucher_response.dart';
import 'package:apex_restaurant/featchers/cart/data/models/save_table_data.dart';
import 'package:apex_restaurant/featchers/orders/data/model/invoice_report_response.dart';
import 'package:apex_restaurant/featchers/pos/data/models/category_model.dart';

import '../../../../core/shared/model/settings_model.dart';
import '../../data/enums/cart_enum.dart';
import '../../data/models/dynamic_discount.dart';
import '../../data/models/invoice_request.dart';
import '../../data/models/pos_client_model.dart';
import '../../data/models/waiter_model.dart';
import '../../../pos/data/models/delivery_company.dart';
import '../../../pos/data/models/restaurant_item.dart';
import '../../../pos/domain/entities/order_item.dart';
import '../../../tables/domain/entities/table_entity.dart';
import 'package:equatable/equatable.dart';

part 'cart_invoice_mode.dart';
part '../../domain/extensions/cart_state_discounts.dart';
part '../../domain/extensions/cart_state_calculation.dart';
part '../../domain/extensions/cart_state_request.dart';
part '../../domain/extensions/cart_state_return_calculation.dart';

enum DiscountTypeEnum { coupon, direct }

enum CartStatus {
  initial,
  loading,
  pindingLoading,
  saveDineInInvoiceLoading,
  success,
  pindingSuccess,
  saveDineInInvoiceSuccess,
  failure,
  pindingFailure,
  saveDineInInvoiceFailure,
  itemsUpdateing,
  itemsUpdated,
  invoiceReportLoading,
  invoiceReportSuccess,
  invoiceReportFailure,
}

enum DiscountSource { none, dynamic, customer, size, manualInvoice, manualItem }

class CartState extends Equatable {
  final SettingsModel? settingsModel;
  final UserSettingModel? userSettingModel;
  final CartOrderType selectedOrderType;
  final bool justRestored;
  final bool isPreviousInvoice;
  final String? calculationCartId;
  final CalculationResult? calculationResult;
  final CartStatus status;
  final DiscountTypeEnum selectedDiscountType;
  final ClientAddressModel? selectedAddress;
  final TableEntity? selectedTable;
  final DateTime? fromBranchDateTime;
  final List<OrderItem> items;
  final List<DynamicDiscountModel> activeDiscounts;
  final String? dynamicDiscountsErrorMessage;
  final RestaurantPosDiscountRequest? restaurantPosDiscountRequest;
  final DynamicDiscountModel? activeDiscountModel;
  final RestaurantPosDiscountRequest? customerDiscount;
  final CheckVoucherResponse? voucherData;
  final List<WaiterModel> waiters;
  final List<WaiterModel> deliveryAgents;
  final List<DeliveryCompanyModel> companiesList;
  final SaveTableData? saveTableData;
  final InvoiceReportResponse? invoiceReportResponse;
  final List<PosClientModel> persons;
  final PosClientModel? selectedPerson;
  final DeliveryCompanyModel? selectedDeliveryCompany;
  final WaiterModel? selectedWaiter;
  final WaiterModel? selectedDeliveryMan;
  final double discountAmount;
  final bool canEdit;
  final bool isLoading;
  final bool isLoadingPersons;
  final String? personsErrorMessage;
  final String? cartDataErrorMessage;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;
  final int? invoiceId;
  final bool isPending;
  final int? orderNumber;
  final String? invoiceCode;
  final String? voucherId;
  final DateTime? restoredInvoiceDate;
  final bool? isReturnInvoice;
  final bool priceIncludeVat;
  final Map<String, double> returnInvoiceDiscountShares;
  final List<int>? itemsHasError;
  const CartState({
    this.selectedOrderType = CartOrderType.TAKEAWAY,
    this.selectedDiscountType = DiscountTypeEnum.coupon,
    this.justRestored = false,
    this.isPreviousInvoice = false,
    this.status = CartStatus.initial,
    this.items = const [],
    this.fromBranchDateTime,
    this.waiters = const [],
    this.deliveryAgents = const [],
    this.persons = const [],
    this.selectedDeliveryCompany,
    this.selectedWaiter,
    this.selectedDeliveryMan,
    this.discountAmount = 0.0,
    this.isLoading = false,
    this.isLoadingPersons = false,
    this.personsErrorMessage,
    this.cartDataErrorMessage,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
    this.selectedAddress,
    this.selectedPerson,
    this.activeDiscounts = const [],
    this.dynamicDiscountsErrorMessage,
    this.activeDiscountModel,
    this.restaurantPosDiscountRequest,
    this.customerDiscount,
    this.selectedTable,
    this.settingsModel,
    this.canEdit = true,
    this.companiesList = const [],
    this.saveTableData,
    this.invoiceReportResponse,
    this.invoiceId,
    this.isPending = false,
    this.orderNumber,
    this.invoiceCode,
    this.voucherId,
    this.restoredInvoiceDate,
    this.voucherData,
    this.isReturnInvoice,
    this.priceIncludeVat = false,
    this.calculationCartId,
    this.calculationResult,
    this.returnInvoiceDiscountShares = const <String, double>{},
    this.userSettingModel,
    this.itemsHasError,
  });

  // ---------------------------------------------------------------------------
  // Invoice mode (the ONLY place that decides "return" vs "normal")
  // ---------------------------------------------------------------------------

  CartInvoiceMode get mode => isReturnInvoice == true
      ? const ReturnInvoiceMode()
      : const StandardInvoiceMode();

  bool get isReturn => mode.isReturn;
  bool get canEitDeliveryCost => mode.canEitDeliveryCost(this);
  bool get canEditInvoice =>
      canEdit && mode.allowsEditing && !isPreviousInvoice;
  bool get canRemoveInvoice => canEdit && !isPreviousInvoice;
  bool get canEditInvoiceDate =>
      canEdit &&
      !isPreviousInvoice &&
      (settingsModel?.posRestaurant?.editingOnDate ?? false);
  bool get viewOfferIngredientsInInvoice =>
      settingsModel?.posRestaurant?.viewOfferIngredientsInInvoice ?? false;

  // ---------------------------------------------------------------------------
  // Small shared getters
  // ---------------------------------------------------------------------------

  bool get isDeliveryOrder =>
      selectedOrderType == CartOrderType.DELIVERY ||
      selectedOrderType == CartOrderType.DELIVERY_COMPANY;

  bool get hasTobaccoItems => items.any((i) => i.menuItem.isTobaccoTax == true);

  DateTime get fromBranchDate =>
      fromBranchDateTime ?? DateTime.now().add(const Duration(minutes: 1));
  DateTime get invoiceDate =>
      (settingsModel?.posRestaurant?.editingOnDate ?? false)
      ? restoredInvoiceDate ?? DateTime.now()
      : DateTime.now();

  // ---------------------------------------------------------------------------
  // copyWith / props
  // ---------------------------------------------------------------------------

  CartState copyWith({
    int? invoiceId,
    SettingsModel? settingsModel,
    UserSettingModel? userSettingModel,
    CartOrderType? selectedOrderType,
    DiscountTypeEnum? selectedDiscountType,
    bool? justRestored,
    bool? canEdit,
    ClientAddressModel? selectedAddress,
    RestaurantPosDiscountRequest? restaurantPosDiscountRequest,
    RestaurantPosDiscountRequest? customerDiscount,
    double? couponDiscountvalue,
    CartStatus? status,
    List<OrderItem>? items,
    List<DynamicDiscountModel>? activeDiscounts,
    String? dynamicDiscountsErrorMessage,
    bool clearDynamicDiscountsError = false,
    DynamicDiscountModel? activeDiscountModel,
    List<WaiterModel>? waiters,
    List<WaiterModel>? deliveryAgents,
    List<DeliveryCompanyModel>? companiesList,
    CheckVoucherResponse? voucherData,
    List<PosClientModel>? persons,
    PosClientModel? selectedPerson,
    DeliveryCompanyModel? selectedDeliveryCompany,
    WaiterModel? selectedWaiter,
    WaiterModel? selectedDeliveryMan,
    double? discountAmount,
    bool? isLoading,
    bool? isLoadingPersons,
    String? personsErrorMessage,
    bool clearPersonsError = false,
    String? cartDataErrorMessage,
    bool clearCartDataError = false,
    bool clearSettings = false,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    TableEntity? selectedTable,
    DateTime? fromBranchDateTime,
    bool? isPending,
    int? orderNumber,
    String? invoiceCode,
    String? voucherId,
    DateTime? restoredInvoiceDate,
    bool? isPreviousInvoice,
    SaveTableData? saveTableData,
    InvoiceReportResponse? invoiceReportResponse,
    String? calculationCartId,
    CalculationResult? calculationResult,
    Map<String, double>? returnInvoiceDiscountShares,
    List<int>? itemsHasError,
    // Flags to force an explicit null
    bool clearActiveDiscountModel = false,
    bool clearRestaurantPosDiscountRequest = false,
    bool clearCustomerDiscount = false,
    bool clearVoucherDiscountValue = false,
    bool clearAddress = false,
    bool clearSelectedPerson = false,
    bool clearSelectedDeliveryCompany = false,
    bool clearSelectedWaiter = false,
    bool clearSelectedDeliveryMan = false,
    bool clearSelectedTable = false,
    bool clearFromBranchDateTime = false,
    bool clearInvoiceId = false,
    bool clearCart = false,
    bool clearCalculationCart = false,
    bool clearCalculationResult = false,
    bool clearMessage = false,
    bool? isReturnInvoice,
    bool? priceIncludeVat,
  }) {
    return CartState(
      settingsModel: clearSettings ? null : settingsModel ?? this.settingsModel,
      userSettingModel: userSettingModel ?? this.userSettingModel,
      selectedOrderType: clearCart
          ? CartOrderType.TAKEAWAY
          : selectedOrderType ?? this.selectedOrderType,
      selectedDiscountType: clearCart
          ? DiscountTypeEnum.coupon
          : selectedDiscountType ?? this.selectedDiscountType,
      selectedAddress: clearCart || clearAddress
          ? null
          : selectedAddress ?? this.selectedAddress,
      status: status ?? this.status,
      items: items ?? this.items,
      activeDiscounts: activeDiscounts ?? this.activeDiscounts,
      dynamicDiscountsErrorMessage: clearDynamicDiscountsError
          ? null
          : dynamicDiscountsErrorMessage ?? this.dynamicDiscountsErrorMessage,
      justRestored: clearCart ? false : justRestored ?? this.justRestored,
      canEdit: canEdit ?? this.canEdit,
      activeDiscountModel: clearActiveDiscountModel
          ? null
          : (activeDiscountModel ?? this.activeDiscountModel),
      waiters: waiters ?? this.waiters,
      persons: persons ?? this.persons,
      selectedPerson: clearSelectedPerson
          ? null
          : selectedPerson ?? this.selectedPerson,
      deliveryAgents: deliveryAgents ?? this.deliveryAgents,
      selectedDeliveryCompany: clearCart || clearSelectedDeliveryCompany
          ? null
          : selectedDeliveryCompany ?? this.selectedDeliveryCompany,
      selectedWaiter: clearCart || clearSelectedWaiter
          ? null
          : selectedWaiter ?? this.selectedWaiter,
      selectedDeliveryMan: clearCart || clearSelectedDeliveryMan
          ? null
          : selectedDeliveryMan ?? this.selectedDeliveryMan,
      discountAmount: clearCart ? 0.0 : discountAmount ?? this.discountAmount,
      voucherData:
          clearCart || (clearVoucherDiscountValue && voucherData == null)
          ? null
          : voucherData ?? this.voucherData,
      isLoading: isLoading ?? this.isLoading,
      isLoadingPersons: isLoadingPersons ?? this.isLoadingPersons,
      personsErrorMessage: clearPersonsError
          ? null
          : personsErrorMessage ?? this.personsErrorMessage,
      cartDataErrorMessage: clearCartDataError
          ? null
          : cartDataErrorMessage ?? this.cartDataErrorMessage,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearMessage ? null : errorMessage ?? this.errorMessage,
      successMessage: clearMessage
          ? null
          : successMessage ?? this.successMessage,
      restaurantPosDiscountRequest: clearRestaurantPosDiscountRequest
          ? null
          : (restaurantPosDiscountRequest ?? this.restaurantPosDiscountRequest),
      customerDiscount: clearCustomerDiscount
          ? null
          : (customerDiscount ?? this.customerDiscount),
      selectedTable: clearCart || clearSelectedTable
          ? null
          : selectedTable ?? this.selectedTable,
      fromBranchDateTime: clearCart || clearFromBranchDateTime
          ? null
          : fromBranchDateTime ?? this.fromBranchDateTime,
      companiesList: companiesList ?? this.companiesList,
      invoiceId: clearInvoiceId ? null : invoiceId ?? this.invoiceId,
      isPending: isPending ?? this.isPending,
      voucherId: clearInvoiceId ? null : voucherId ?? this.voucherId,
      orderNumber: clearInvoiceId ? null : orderNumber ?? this.orderNumber,
      invoiceCode: clearInvoiceId ? null : invoiceCode ?? this.invoiceCode,
      restoredInvoiceDate: clearInvoiceId
          ? null
          : restoredInvoiceDate ?? this.restoredInvoiceDate,
      isPreviousInvoice: isPreviousInvoice ?? this.isPreviousInvoice,
      isReturnInvoice: clearCart
          ? false
          : isReturnInvoice ?? this.isReturnInvoice,
      priceIncludeVat: clearCart
          ? false
          : priceIncludeVat ?? this.priceIncludeVat,
      saveTableData: saveTableData ?? this.saveTableData,
      invoiceReportResponse:
          invoiceReportResponse ?? this.invoiceReportResponse,
      calculationCartId: clearCalculationCart
          ? null
          : calculationCartId ?? this.calculationCartId,
      calculationResult: clearCalculationResult
          ? null
          : calculationResult ?? this.calculationResult,
      returnInvoiceDiscountShares: clearCart
          ? const <String, double>{}
          : returnInvoiceDiscountShares ?? this.returnInvoiceDiscountShares,
      itemsHasError: itemsHasError,
    );
  }

  @override
  List<Object?> get props => [
    settingsModel,
    userSettingModel,
    selectedOrderType,
    selectedDiscountType,
    justRestored,
    selectedAddress,
    status,
    items,
    activeDiscounts,
    dynamicDiscountsErrorMessage,
    restaurantPosDiscountRequest,
    customerDiscount,
    activeDiscountModel,
    waiters,
    deliveryAgents,
    persons,
    selectedPerson,
    companiesList,
    selectedDeliveryCompany,
    selectedWaiter,
    selectedDeliveryMan,
    fromBranchDateTime,
    discountAmount,
    isLoading,
    isLoadingPersons,
    personsErrorMessage,
    cartDataErrorMessage,
    isSubmitting,
    errorMessage,
    successMessage,
    isPending,
    canEdit,
    selectedTable,
    voucherId,
    invoiceCode,
    orderNumber,
    restoredInvoiceDate,
    voucherData,
    isPreviousInvoice,
    isReturnInvoice,
    priceIncludeVat,
    saveTableData,
    invoiceReportResponse,
    calculationCartId,
    calculationResult,
    returnInvoiceDiscountShares,
    itemsHasError,
  ];
}
