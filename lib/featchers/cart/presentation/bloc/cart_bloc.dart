import 'dart:async';
import 'dart:developer';

import 'package:apex_restaurant/core/helpers/restaurant_constants.dart';
import 'package:apex_restaurant/core/helpers/transactionid_generator.dart';
import 'package:apex_restaurant/core/service/api_constants.dart';
import 'package:apex_restaurant/core/shared/entity/base_request.dart';
import 'package:apex_restaurant/core/shared/usescase/shared_usescase.dart';
import 'package:apex_restaurant/featchers/calculation/data/models/calculation_requests.dart';
import 'package:apex_restaurant/featchers/calculation/data/models/calculation_result.dart';
import 'package:apex_restaurant/featchers/calculation/data/models/enums/calculation_enums.dart';
import 'package:apex_restaurant/featchers/calculation/data/models/item_line_preview.dart';
import 'package:apex_restaurant/featchers/calculation/domain/return_invoice_calculator.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/add_item_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/apply_discount_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/clear_calculation_items_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/edit_calculation_item_usecase.dart.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/edit_list_of_item_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/open_new_cart_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/remove_calculation_cart_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/remove_calculation_item_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/set_pos_type_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/voucher_usecases.dart';
import 'package:apex_restaurant/featchers/cart/data/models/restored_cart_data.dart';
import 'package:apex_restaurant/featchers/cart/domain/extensions/item_to_edit_item_request.dart';
import 'package:apex_restaurant/featchers/cart/domain/extensions/order_item_calculation_extension.dart';
import 'package:apex_restaurant/featchers/pos/data/models/restaurant_item.dart';
import 'package:apex_restaurant/featchers/pos/domain/entities/get_items_request_model.dart';
import 'package:apex_restaurant/featchers/pos/domain/usecases/pos_usecases.dart';
import 'package:apex_restaurant/core/shared/model/settings_model.dart';
import 'package:apex_restaurant/core/shared/model/user_setting_model.dart';

import '../../../../core/service/api_result.dart';
import '../../data/enums/cart_enum.dart';
import '../../data/models/dynamic_discount.dart';
import '../../data/models/pos_client_model.dart';
import '../../domain/usescase/cart_usescase.dart';
import '../../../pos/data/models/category_model.dart';
import '../../../pos/domain/entities/order_item.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final GetWaitersUseCase getWaitersUseCase;
  final GetDeliveryAgentsUseCase getDeliveryAgentsUseCase;
  final ApplyDiscountUseCase applyDiscountUseCase;
  final CheckVoucherUseCase checkVoucherUseCase;
  final SavePendingRestaurantPosInvoiceUseCase
  savePendingRestaurantPosInvoiceUseCase;
  final SaveBookingTableRestaurantPosInvoiceUseCase
  saveBookingTableRestaurantPosInvoiceUseCase;
  final GetInvoiceReportUseCase getInvoiceReportUseCase;
  final GetAllDeliveryCompanyUseCase getAllDeliveryCompanyUseCase;
  final GetPosMenuItemsUseCase getMenuItemsByCompanyIdUseCase;
  final GetAllPosClientsUseCase getAllPersonsUseCase;
  final AddPosClientUseCase addPosClientUseCase;
  final UpdatePosClientUseCase updatePosClientUseCase;
  final GetDynamicInvoiceDiscountUseCase getDynamicInvoiceDiscountUseCase;
  final GetSettingsUseCase getSettingsUseCase;
  final GetUserSettingsUseCase getUserSettingsUseCase;
  final AddCalculationItemUseCase addCalculationItemUseCase;
  final OpenNewCalculationCartUseCase openNewCalculationCartUseCase;

  final EditCalculationItemUseCase editCalculationItemUseCase;
  final EditListOfItemUsecase editListOfItemUsecase;
  final RemoveCalculationItemUsecase removeCalculationItemUsecase;
  final ClearCalculationItemsUseCase clearCalculationItemsUseCase;
  final RemoveCalculationCartUseCase removeCalculationCartUseCase;
  final SetCalculationPosTypeUseCase setPosTypeUseCase;
  final SetDiscountOnTotalUseCase setDiscountOnTotalUseCase;
  final AddCalculationVoucherUseCase addVoucherUseCase;
  final RemoveCalculationVoucherUseCase removeVoucherUseCase;
  final Map<int, int> _returnLimits = {};
  String? _serverPosKey;
  String? _serverInvoiceKey;
  String? _serverVoucherKey;
  bool _serverSnapshotValid = false;
  ReturnInvoiceContext? _returnContext;

  int returnLimitFor(OrderItem item) {
    final current = (item.availableQuantity ?? 0).toInt();
    final key = item.invoiceDetailsId;
    if (key == null) return current;
    return _returnLimits[key] ?? current;
  }

  final Map<int, int> _addonReturnLimits = {};

  int returnAddonLimitFor(AdditiveModel addon) {
    final current = (addon.availableQuantity ?? 0).toInt();
    final key = addon.invoiceDetailsId;
    if (key == null) return current;
    return _addonReturnLimits[key] ?? current;
  }

  Future<void> _tail = Future.value();
  Future<void> _serial(Future<void> Function() task) {
    final next = _tail.then((_) => task());
    _tail = next.then((_) {}, onError: (_) {});
    return next;
  }

  void _onSerial<E extends CartEvent>(
    Future<void> Function(E, Emitter<CartState>) handler,
  ) => on<E>((event, emit) => _serial(() => handler(event, emit)));

  String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');
  CartBloc({
    required this.getWaitersUseCase,
    required this.getDeliveryAgentsUseCase,
    required this.applyDiscountUseCase,
    required this.savePendingRestaurantPosInvoiceUseCase,
    required this.saveBookingTableRestaurantPosInvoiceUseCase,
    required this.getAllPersonsUseCase,
    required this.addPosClientUseCase,
    required this.updatePosClientUseCase,
    required this.getDynamicInvoiceDiscountUseCase,
    required this.getSettingsUseCase,
    required this.getUserSettingsUseCase,
    required this.getAllDeliveryCompanyUseCase,
    required this.checkVoucherUseCase,
    required this.getMenuItemsByCompanyIdUseCase,
    required this.getInvoiceReportUseCase,
    required this.addCalculationItemUseCase,
    required this.openNewCalculationCartUseCase,
    required this.editCalculationItemUseCase,
    required this.removeCalculationItemUsecase,
    required this.editListOfItemUsecase,
    required this.clearCalculationItemsUseCase,
    required this.removeCalculationCartUseCase,
    required this.setPosTypeUseCase,
    required this.setDiscountOnTotalUseCase,
    required this.addVoucherUseCase,
    required this.removeVoucherUseCase,
  }) : super(const CartState()) {
    on<OpenNewCartEvent>(_onOpenCalculationCart);
    on<LoadCartDataEvent>(_onLoadCartData);
    on<LoadPersonsData>(_onLoadPersonData);
    on<SyncCartItemsEvent>(_onSyncCartItems);
    on<SelectPersonEvent>(_onSelectPerson);

    _onSerial<AddOrderItemToCartEvent>(_onAddOrderItem);
    _onSerial<UpdateItemQuantityEvent>(_onUpdateItemQuantity);
    _onSerial<RemoveItemEvent>(_onRemoveItem);
    _onSerial<EditCartItemEvent>(_onEditCartItem);
    _onSerial<ChangeOrderTypeEvent>(_onChangeOrderType);
    _onSerial<ChangeDeliveryCostEvent>(_onChecngeDeliveryCoast);

    _onSerial<SelectCartTableEvent>(_onSelectTable);
    _onSerial<UpdateItemsPriceWithCompanyEvent>(_updateItemsPriceForCompanies);
    _onSerial<ClearCartEvent>(_onClearCartEvent);
    _onSerial<ApplyDiscountEvent>(_onApplyDiscount);
    _onSerial<ClearDiscountEvent>(_onClearDiscount);
    _onSerial<ApplyVoucherDiscountEvent>(_onApplyVoucherDiscount);
    _onSerial<ClearVoucherDiscountEvent>(_onClearVoucher);

    _onSerial<SyncRestoredInvoiceEvent>(_onSyncRestoredInvoice);
    on<SetItemsHasErrorsEvent>((event, emit) {
      emit(state.copyWith(itemsHasError: event.additionData));
    });
    on<UpdateInvoiceDateEvent>((event, emit) {
      emit(state.copyWith(restoredInvoiceDate: event.invoiceDate));
    });
    on<UpdateSettingsEvent>((event, emit) {
      emit(
        state.copyWith(
          settingsModel: event.settings,
          userSettingModel: event.userSettingModel,
          clearMessage: true,
        ),
      );
    });

    on<SelectWaiterEvent>(
      (event, emit) => emit(
        state.copyWith(selectedWaiter: event.waiter, clearMessage: true),
      ),
    );
    on<UpdateTakeawayDateTimeEvent>(
      (event, emit) => emit(
        state.copyWith(
          fromBranchDateTime: event.takeawayDateTime,
          clearMessage: true,
        ),
      ),
    );
    on<SelectDeliveryManEvent>(
      (event, emit) => emit(
        state.copyWith(
          selectedDeliveryMan: event.deliveryMan,
          clearMessage: true,
        ),
      ),
    );
    on<SelectDeliveryCompanyEvent>((event, emit) {
      emit(
        state.copyWith(
          selectedDeliveryCompany: event.deliveryCompanyModel,
          clearMessage: true,
        ),
      );
      add(UpdateItemsPriceWithCompanyEvent());
    });
    on<AcknowledgeCartRestoredEvent>((event, emit) {
      emit(
        state.copyWith(
          justRestored: false,
          errorMessage: null,
          successMessage: null,
          clearMessage: true,
        ),
      );
    });
    on<ChangeDiscountTypeEvent>(
      (event, emit) => emit(
        state.copyWith(
          selectedDiscountType: event.discountType,
          clearMessage: true,
        ),
      ),
    );
    on<HoldOrderEvent>(_onHoldOrder);
    on<SaveTableOrderEvent>(_saveTableOrder);
    on<GetInvoiceReportEvent>(_onInvoiceReport);
    on<AddPosClientEvent>(_addPosClient);
    on<UpdatePosClientEvent>(_updatePosClient);
    on<LoadDynamicDiscountsEvent>(_onLoadDynamicDiscounts);
    on<ChangeAddressEvent>(_onChangeAddress);
  }

  Future<void> _refreshSettings(Emitter<CartState> emit) async {
    final (settingsResponse, userSettingsResponse) = await (
      getSettingsUseCase(),
      getUserSettingsUseCase(userId: ApiConstants.userId ?? 0),
    ).wait;

    SettingsModel? latestSettings;
    UserSettingModel? latestUserSettings;
    String? settingsError;

    settingsResponse.when(
      success: (data) {
        if (data.result == 1) {
          latestSettings = data.data;
        } else {
          settingsError = data.errorMessageAr ?? 'فشل في تحميل الإعدادات';
        }
      },
      failure: (error) {
        settingsError =
            error.apiErrorModel.errorMessageAr ?? 'خطأ في تحميل الإعدادات';
      },
    );

    userSettingsResponse.when(
      success: (data) {
        if (data.result == 1) {
          latestUserSettings = data.data;
        } else {
          settingsError ??=
              data.errorMessageAr ?? 'فشل في تحميل إعدادات المستخدم';
        }
      },
      failure: (error) {
        settingsError ??=
            error.apiErrorModel.errorMessageAr ??
            'خطأ في تحميل إعدادات المستخدم';
      },
    );

    if (latestSettings == null || latestUserSettings == null) {
      throw Exception(settingsError ?? 'تعذر تحميل إعدادات النظام والمستخدم');
    }

    // Publish both refreshed models before building/sending OpenNewCart.
    emit(
      state.copyWith(
        settingsModel: latestSettings,
        userSettingModel: latestUserSettings,
      ),
    );
  }

  Future<void> _onOpenCalculationCart(
    OpenNewCartEvent event,
    Emitter<CartState> emit,
  ) async {
    try {
      emit(state.copyWith(status: CartStatus.loading, clearMessage: true));

      // Refresh system + user settings before creating a new calculation cart.
      await _refreshSettings(emit);

      // Build the request only after refreshing settings, so VAT, decimals,
      // and other configuration values are never taken from stale state.
      final cartId = await openNewCalculationCartUseCase(_openCartRequest());
      _resetCalculationSyncState();
      _serverSnapshotValid =
          true; // OpenNewCart starts with an empty item list.

      emit(
        state.copyWith(
          calculationCartId: cartId,
          calculationResult: const CalculationResult(),
          status: CartStatus.success,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: CartStatus.failure, errorMessage: e.toString()),
      );
    }
  }

  void _onChangeAddress(ChangeAddressEvent event, Emitter<CartState> emit) {
    emit(
      state.copyWith(
        selectedAddress: event.address,
        status: CartStatus.initial,
        clearMessage: true,
      ),
    );
  }

  Future<void> _onEditCartItem(
    EditCartItemEvent event,
    Emitter<CartState> emit,
  ) async {
    if (event.index < 0 || event.index >= state.items.length) return;
    final oldItems = List<OrderItem>.from(state.items);
    final items = List<OrderItem>.from(oldItems);
    final old = items[event.index];

    final isReturn = state.isReturnInvoice == true;
    var quantity = event.quantity;
    int? returnQuantity;

    if (isReturn) {
      final limit = returnLimitFor(old);
      if (limit <= 0) return;
      returnQuantity = event.quantity.clamp(1, limit).toInt();
      quantity = old.quantity;
    }

    items[event.index] = _withUniqueTransactionIds(
      old.copyWith(
        selectedSize: event.selectedSize,
        addons: event.selectedAddons,
        quantity: quantity,
        availableQuantity: returnQuantity?.toDouble() ?? old.availableQuantity,
        notes: event.notes,
        discount: isReturn ? old.discount : event.discount,
        isPercentageDiscount: isReturn
            ? old.isPercentageDiscount
            : event.isPercentageDiscount,
      ),
      ignoreIndex: event.index,
    );

    emit(state.copyWith(items: items, clearMessage: true));
    if (state.isReturn) {
      _applyReturnCalculation(emit);
      return;
    }

    await _syncCalculationItems(
      oldItems: oldItems,
      newItems: items,
      emit: emit,
    );
  }

  Future<void> _updateItemsPriceForCompanies(
    UpdateItemsPriceWithCompanyEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state.items.isEmpty) {
      emit(state.copyWith(status: CartStatus.itemsUpdated, clearMessage: true));
      return;
    }

    if (state.isReturn) {
      emit(state.copyWith(status: CartStatus.itemsUpdated, clearMessage: true));
      return;
    }

    final oldItems = List<OrderItem>.from(state.items);

    emit(state.copyWith(status: CartStatus.itemsUpdateing, clearMessage: true));

    try {
      final response = await getMenuItemsByCompanyIdUseCase(
        GetItemsRequest(
          itemIds: oldItems.map((item) => item.menuItem.itemId).toList(),
          companyId: state.selectedOrderType == CartOrderType.DELIVERY_COMPANY
              ? state.selectedDeliveryCompany?.id
              : null,
        ),
      );

      final fetchedItems = response.when(
        success: (data) => data.data ?? <RestaurantItem>[],
        failure: (error) => throw Exception(
          error.apiErrorModel.errorMessageAr ?? 'تعذر تحديث أسعار الأصناف',
        ),
      );

      if (fetchedItems.isEmpty) {
        emit(
          state.copyWith(status: CartStatus.itemsUpdated, clearMessage: true),
        );
        return;
      }

      final updatedItems = _updatePrices(fetchedItems);

      // Update local items first so the calculation extensions resolve
      // discounts using the latest item prices and selected sizes.
      emit(state.copyWith(items: updatedItems, clearMessage: true));

      // Rebuild all calculation rows:
      // - Updates POS type.
      // - Applies the new size discount.
      // - Updates item prices.
      // - Re-adds addons.
      // - Re-applies invoice discount or voucher.
      await _recalculate(emit);
    } catch (e) {
      _resetCalculationSyncState();

      emit(state.copyWith(status: CartStatus.failure, errorMessage: _msg(e)));
    }
  }

  List<OrderItem> _updatePrices(List<RestaurantItem> items) {
    final oldItems = state.items;
    final List<OrderItem> newItems = [];

    final fetchedById = <int, RestaurantItem>{
      for (final item in items) item.itemId: item,
    };

    for (final oldItem in oldItems) {
      final newItem = fetchedById[oldItem.menuItem.itemId];
      if (newItem == null) {
        newItems.add(oldItem);
        continue;
      }

      final selectedSize = newItem.sizes
          .where((size) => size.sizeId == oldItem.selectedSize?.sizeId)
          .firstOrNull;

      newItems.add(
        oldItem.copyWith(
          menuItem: newItem,
          selectedSize:
              selectedSize ??
              (newItem.sizes.isNotEmpty ? newItem.sizes.first : null),
        ),
      );
    }

    return newItems;
  }

  // Future<void> _onSyncRestoredInvoice(
  //   SyncRestoredInvoiceEvent event,
  //   Emitter<CartState> emit,
  // ) async {
  //   final data = event.data;

  //   _returnLimits.clear();
  //   _addonReturnLimits.clear();
  //   if (data.isReturnInvoice == true) {
  //     for (final i in data.items) {
  //       final id = i.invoiceDetailsId;
  //       if (id != null) _returnLimits[id] = (i.availableQuantity ?? 0).toInt();
  //       for (final a in i.addons) {
  //         final aid = a.invoiceDetailsId;
  //         if (aid != null) {
  //           _addonReturnLimits[aid] = (a.availableQuantity ?? 0).toInt();
  //         }
  //       }
  //     }
  //   }
  //   // await _discardCalculationCart(emit);
  //   // 1. Determine discount strategy based on restored invoice data
  //   final hasInvoiceDiscount =
  //       data.restaurantPosDiscountRequest != null &&
  //       (data.restaurantPosDiscountRequest!.value) > 0;

  //   // 2. Clear opposing entity selections based on Order Type (Clean State Isolation)
  //   final isDineIn = data.orderType == CartOrderType.DINE_IN;
  //   final isDelivery = data.orderType == CartOrderType.DELIVERY;

  //   final matchedPerson = state.persons
  //       .where((p) => p.id == data.client?.id)
  //       .firstOrNull;

  //   final selectedPerson = matchedPerson ?? data.client;

  //   final loadedAddresses = selectedPerson?.personAddress ?? [];

  //   final personAddresses = loadedAddresses.isNotEmpty
  //       ? loadedAddresses
  //       : (data.client?.personAddress ?? <ClientAddressModel>[]);

  //   final selectedAddress = isDelivery
  //       ? personAddresses
  //                 .where((address) => address.id == data.address?.id)
  //                 .firstOrNull ??
  //             personAddresses.firstOrNull
  //       : null;
  //   final isDeliveryCompany = data.orderType == CartOrderType.DELIVERY_COMPANY;
  //   final selectedDeliveryCompany =
  //       isDeliveryCompany && state.companiesList.isNotEmpty
  //       ? state.companiesList
  //             .where((c) => c.id == data.deliveryCompany?.id)
  //             .firstOrNull
  //       : null;

  //   final selectedDiscount =
  //       data.invoiceDiscount?.typeInvoiceDiscountApplied ==
  //           TypeDiscountApplied.autoDiscountApplied
  //       ? state.activeDiscounts
  //             .where((d) => d.discount?.id == data.invoiceDiscount?.id)
  //             .firstOrNull
  //       : null;
  //   emit(
  //     state.copyWith(
  //       // Primary Restored Data
  //       activeDiscountModel: selectedDiscount,

  //       calculationCartId: data.cartId,
  //       items: data.items,
  //       invoiceId: data.invoiceID,
  //       selectedOrderType: data.orderType,
  //       fromBranchDateTime: data.invoiceDate,
  //       canEdit: event.canEdit,
  //       isPending: event.isPending,
  //       isPreviousInvoice:
  //           !(event.data.isReturnInvoice ?? false) && !event.isPending,
  //       selectedWaiter: isDineIn ? data.waiter : null,
  //       clearSelectedWaiter: !isDineIn || data.waiter == null,
  //       selectedDeliveryMan: isDelivery
  //           ? state.deliveryAgents
  //                     .where((d) => d.id == data.deliveryMan?.id)
  //                     .firstOrNull ??
  //                 data.deliveryMan
  //           : null,
  //       clearSelectedDeliveryMan: !isDelivery || data.deliveryMan == null,
  //       selectedPerson: selectedPerson,
  //       selectedAddress: selectedAddress,
  //       clearSelectedPerson: data.client == null,
  //       clearAddress: selectedAddress == null,
  //       selectedDeliveryCompany:
  //           selectedDeliveryCompany ?? data.deliveryCompany,
  //       clearSelectedDeliveryCompany:
  //           !isDeliveryCompany ||
  //           (selectedDeliveryCompany == null && data.deliveryCompany == null),
  //       clearSelectedTable: !isDineIn || data.table == null,
  //       voucherId: data.voucherId,
  //       voucherData: data.voucherData,
  //       invoiceCode: data.invoiceCode,
  //       orderNumber: data.orderNumber,
  //       selectedTable: isDineIn ? data.table : null,
  //       // Discount Configuration
  //       restaurantPosDiscountRequest: data.restaurantPosDiscountRequest,
  //       selectedDiscountType: hasInvoiceDiscount
  //           ? DiscountTypeEnum.direct
  //           : DiscountTypeEnum.coupon,
  //       discountAmount: hasInvoiceDiscount
  //           ? (data.restaurantPosDiscountRequest!.value)
  //           : 0.0,
  //       returnInvoiceDiscountShares: data.returnInvoiceDiscountShares,

  //       justRestored: true,
  //       isLoading: false,
  //       errorMessage: null,
  //       successMessage: null,
  //       clearMessage: true,
  //       isReturnInvoice: data.isReturnInvoice,
  //       priceIncludeVat: data.priceIncludeVat,
  //       calculationResult: data.calculationResult,
  //     ),
  //   );
  // }

  Future<void> _onSyncRestoredInvoice(
    SyncRestoredInvoiceEvent event,
    Emitter<CartState> emit,
  ) async {
    final data = event.data;

    _returnLimits.clear();
    _addonReturnLimits.clear();

    final isReturn = data.isReturnInvoice == true;
    final hasInvoiceDiscount =
        data.restaurantPosDiscountRequest != null &&
        data.restaurantPosDiscountRequest!.value > 0;

    final activeDiscounts =
        data.invoiceDynamicDiscounts ?? <DynamicDiscountModel>[];

    final hasChangedItems = data.changedItems?.isNotEmpty == true;

    final hasDiscountForCurrentPosType = activeDiscounts.any(
      (discount) =>
          discount.discount != null &&
          discount.posTypeId == data.orderType.apiValue,
    );

    final shouldRecalculatePending =
        !isReturn &&
        ((event.isPending && !isReturn) ||
            hasChangedItems ||
            hasDiscountForCurrentPosType);
    if (isReturn) {
      for (final item in data.items) {
        final id = item.invoiceDetailsId;

        if (id != null) {
          _returnLimits[id] = (item.availableQuantity ?? 0).toInt();
        }

        for (final addon in item.addons) {
          final addonId = addon.invoiceDetailsId;

          if (addonId != null) {
            _addonReturnLimits[addonId] = (addon.availableQuantity ?? 0)
                .toInt();
          }
        }
      }
    }

    final isDineIn = data.orderType == CartOrderType.DINE_IN;
    final isDelivery = data.orderType == CartOrderType.DELIVERY;
    final isDeliveryCompany = data.orderType == CartOrderType.DELIVERY_COMPANY;

    final matchedPerson = state.persons
        .where((person) => person.id == data.client?.id)
        .firstOrNull;

    final selectedPerson = matchedPerson ?? data.client;

    final loadedAddresses = selectedPerson?.personAddress ?? [];

    final personAddresses = loadedAddresses.isNotEmpty
        ? loadedAddresses
        : (data.client?.personAddress ?? <ClientAddressModel>[]);

    final selectedAddress = isDelivery
        ? personAddresses
                  .where((address) => address.id == data.address?.id)
                  .firstOrNull ??
              personAddresses.firstOrNull
        : null;

    final selectedDeliveryCompany =
        isDeliveryCompany && state.companiesList.isNotEmpty
        ? state.companiesList
              .where((company) => company.id == data.deliveryCompany?.id)
              .firstOrNull
        : null;

    if (shouldRecalculatePending) {
      _resetCalculationSyncState();
    }
    log("calculation cart : ${data.cartId}");
    emit(
      state.copyWith(
        // Restored invoice data.
        clearActiveDiscountModel: true,
        calculationCartId: data.cartId,
        items: data.items,
        invoiceId: data.invoiceID,
        selectedOrderType: data.orderType,
        fromBranchDateTime: data.invoiceDate,
        canEdit: event.canEdit,
        isPending: event.isPending,
        isPreviousInvoice: !isReturn && !event.isPending,

        // Waiter.
        selectedWaiter: isDineIn ? data.waiter : null,
        clearSelectedWaiter: !isDineIn || data.waiter == null,

        // Delivery man.
        selectedDeliveryMan: isDelivery
            ? state.deliveryAgents
                      .where((agent) => agent.id == data.deliveryMan?.id)
                      .firstOrNull ??
                  data.deliveryMan
            : null,
        clearSelectedDeliveryMan: !isDelivery || data.deliveryMan == null,

        // Customer and address.
        selectedPerson: selectedPerson,
        selectedAddress: selectedAddress,
        clearSelectedPerson: data.client == null,
        clearAddress: selectedAddress == null,

        // Delivery company.
        selectedDeliveryCompany:
            selectedDeliveryCompany ?? data.deliveryCompany,
        clearSelectedDeliveryCompany:
            !isDeliveryCompany ||
            (selectedDeliveryCompany == null && data.deliveryCompany == null),

        // Table.
        selectedTable: isDineIn ? data.table : null,
        clearSelectedTable: !isDineIn || data.table == null,

        // Voucher.
        voucherId: data.voucherId,
        voucherData: data.voucherData,

        // Invoice information.
        invoiceCode: data.invoiceCode,
        orderNumber: data.orderNumber,

        // Saved invoice discount configuration.
        restaurantPosDiscountRequest: data.restaurantPosDiscountRequest,
        selectedDiscountType: hasInvoiceDiscount
            ? DiscountTypeEnum.direct
            : DiscountTypeEnum.coupon,
        discountAmount: hasInvoiceDiscount
            ? data.restaurantPosDiscountRequest!.value
            : 0.0,

        // Preserve return invoice discount shares.
        returnInvoiceDiscountShares: data.returnInvoiceDiscountShares,

        // Pending recalculation starts with a clean result.
        settingsModel: isReturn ? null : data.generalSettings,

        activeDiscounts: activeDiscounts,
        clearCalculationResult: shouldRecalculatePending,
        calculationResult: shouldRecalculatePending
            ? null
            : data.calculationResult,
        clearCalculationCart: data.cartId == null,
        // State flags.
        justRestored: true,
        isLoading: false,
        errorMessage: null,
        successMessage: null,
        clearMessage: true,
        isReturnInvoice: isReturn,
        priceIncludeVat: data.priceIncludeVat,
      ),
    );
    if (isReturn) {
      _returnContext = _buildReturnContext(data);
      _applyReturnCalculation(emit);
    } else {
      _returnContext = null;
    }
    if (shouldRecalculatePending) {
      await _recalculate(emit, changedItems: data.changedItems);
    }
  }

  Future<void> _updateListOfItems(
    List<OrderItem> items,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(status: CartStatus.itemsUpdateing, clearMessage: true));

    try {
      final cartId = state.calculationCartId ?? '';
      CalculationResult? response;
      for (final item in items) {
        final request = item.toEditItemRequest();

        response = await editCalculationItemUseCase(
          EditCalculationItemRequest(
            cartId: cartId,
            transactionId: item.transactionId,
            quantity: request.quantity,
            unitPrice: request.unitPrice,
            vatRatio: request.vatRatio,
            itemDiscount: request.discountOnItem.discountValue,
            minimumCharge: request.discountOnItem.minimumCharge,
            maximumDiscount: request.discountOnItem.maximumDiscount,
            isAutoDiscount: request.discountOnItem.isAutoDiscount,
            discountNatural: request.discountOnItem.discountNatural,
          ),
        );
      }

      emit(
        state.copyWith(
          items: items,
          calculationResult: response,
          status: CartStatus.itemsUpdated,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CartStatus.failure, errorMessage: _msg(e)));
    }
  }

  Future<void> _onLoadCartData(
    LoadCartDataEvent event,
    Emitter<CartState> emit,
  ) async {
    final needsWaiters = state.waiters.isEmpty;
    final needsDeliveryAgents = state.deliveryAgents.isEmpty;
    final needsCompanies = state.companiesList.isEmpty;

    if (!needsWaiters && !needsDeliveryAgents && !needsCompanies) {
      emit(state.copyWith(clearCartDataError: true));
      return;
    }

    emit(state.copyWith(isLoading: true, clearCartDataError: true));

    var waitersList = state.waiters;
    var agentsList = state.deliveryAgents;
    var companiesList = state.companiesList;

    final errors = <String>[];

    Future<void> loadWaiters() async {
      try {
        final result = await getWaitersUseCase(
          request: BaseRequest(pageNumber: 1, pageSize: 100),
        );

        result.when(
          success: (data) {
            if (data.result == 1) {
              waitersList = data.data ?? [];
            } else {
              errors.add(data.errorMessageAr ?? 'فشل في تحميل الموظفين');
            }
          },
          failure: (error) {
            errors.add(
              error.apiErrorModel.errorMessageAr ?? 'خطأ في تحميل الموظفين',
            );
          },
        );
      } catch (e) {
        errors.add('خطأ في تحميل الموظفين: $e');
      }
    }

    Future<void> loadDeliveryAgents() async {
      try {
        final result = await getDeliveryAgentsUseCase(
          request: BaseRequest(pageNumber: 1, pageSize: 100),
        );

        result.when(
          success: (data) {
            if (data.result == 1) {
              agentsList = data.data ?? [];
            } else {
              errors.add(data.errorMessageAr ?? 'فشل في تحميل مندوبي التوصيل');
            }
          },
          failure: (error) {
            errors.add(
              error.apiErrorModel.errorMessageAr ??
                  'خطأ في تحميل مندوبي التوصيل',
            );
          },
        );
      } catch (e) {
        errors.add('خطأ في تحميل مندوبي التوصيل: $e');
      }
    }

    Future<void> loadCompanies() async {
      try {
        final result = await getAllDeliveryCompanyUseCase();

        result.when(
          success: (data) {
            if (data.result == 1) {
              companiesList = data.data ?? [];
            } else {
              errors.add(data.errorMessageAr ?? 'فشل في تحميل شركات التوصيل');
            }
          },
          failure: (error) {
            errors.add(
              error.apiErrorModel.errorMessageAr ??
                  'خطأ في تحميل شركات التوصيل',
            );
          },
        );
      } catch (e) {
        errors.add('خطأ في تحميل شركات التوصيل: $e');
      }
    }

    await Future.wait([
      if (needsWaiters) loadWaiters(),
      if (needsDeliveryAgents) loadDeliveryAgents(),
      if (needsCompanies) loadCompanies(),
    ]);

    final selectedWaiter = waitersList
        .where((item) => item.id == state.selectedWaiter?.id)
        .firstOrNull;

    final selectedAgent = agentsList
        .where((item) => item.id == state.selectedDeliveryMan?.id)
        .firstOrNull;

    final selectedCompany = companiesList
        .where((item) => item.id == state.selectedDeliveryCompany?.id)
        .firstOrNull;

    emit(
      state.copyWith(
        isLoading: false,
        waiters: waitersList,
        selectedWaiter:
            selectedWaiter ??
            (state.selectedWaiter == null && waitersList.isNotEmpty
                ? waitersList.first
                : state.selectedWaiter),
        deliveryAgents: agentsList,
        selectedDeliveryMan:
            selectedAgent ??
            (state.selectedDeliveryMan == null && agentsList.isNotEmpty
                ? agentsList.first
                : state.selectedDeliveryMan),
        companiesList: companiesList,
        selectedDeliveryCompany:
            selectedCompany ??
            (state.selectedDeliveryCompany == null && companiesList.isNotEmpty
                ? companiesList.first
                : state.selectedDeliveryCompany),
        cartDataErrorMessage: errors.isEmpty ? null : errors.join('\n'),
        clearCartDataError: errors.isEmpty,
      ),
    );
  }

  Future<void> _onLoadPersonData(
    LoadPersonsData event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(isLoadingPersons: true, clearPersonsError: true));

    try {
      final personsRes = await getAllPersonsUseCase(request: event.request);

      List<PosClientModel>? personsList;
      String? errorMessage;

      personsRes.when(
        success: (data) {
          if (data.result == 1) {
            personsList = data.data ?? [];
          } else {
            errorMessage = data.errorMessageAr ?? 'فشل في تحميل العملاء';
          }
        },
        failure: (error) {
          errorMessage =
              error.apiErrorModel.errorMessageAr ?? 'خطأ في الاتصال بالخادم';
        },
      );

      if (personsList == null) {
        emit(
          state.copyWith(
            isLoadingPersons: false,
            personsErrorMessage: errorMessage ?? 'حدث خطأ أثناء تحميل العملاء',
          ),
        );
        return;
      }

      final currentPerson = state.selectedPerson;
      final selectedPerson = personsList!
          .where((person) => person.id == currentPerson?.id)
          .firstOrNull;

      emit(
        state.copyWith(
          persons: personsList,
          selectedPerson:
              selectedPerson ??
              currentPerson ??
              (personsList?.isNotEmpty == true ? personsList!.first : null),
          isLoadingPersons: false,
          clearPersonsError: true,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoadingPersons: false,
          personsErrorMessage: error.toString(),
        ),
      );
    }
  }

  void _onSyncCartItems(SyncCartItemsEvent event, Emitter<CartState> emit) {
    emit(
      state.copyWith(
        status: CartStatus.itemsUpdated,
        items: event.items,
        clearMessage: true,
      ),
    );
  }

  Future<void> _onAddOrderItem(
    AddOrderItemToCartEvent event,
    Emitter<CartState> emit,
  ) async {
    final oldItems = List<OrderItem>.from(state.items);
    final items = List<OrderItem>.from(oldItems);
    final idx = items.indexWhere(
      (i) =>
          i.menuItem.itemId == event.item.menuItem.itemId &&
          i.selectedSize?.sizeId == event.item.selectedSize?.sizeId &&
          _areAddonsEqual(i.addons, event.item.addons) &&
          i.discount == event.item.discount &&
          i.isPercentageDiscount == event.item.isPercentageDiscount,
    );

    if (idx >= 0) {
      final current = items[idx];
      items[idx] = current.copyWith(
        quantity: current.quantity + event.item.quantity,
      );
    } else {
      items.add(_withUniqueTransactionIds(event.item));
    }

    emit(
      state.copyWith(
        items: items,
        status: CartStatus.itemsUpdateing,
        clearMessage: true,
      ),
    );

    if (state.isReturn) {
      emit(state.copyWith(status: CartStatus.itemsUpdated));
      return;
    }

    await _syncCalculationItems(
      oldItems: oldItems,
      newItems: items,
      emit: emit,
    );
  }

  Future<void> _onUpdateItemQuantity(
    UpdateItemQuantityEvent event,
    Emitter<CartState> emit,
  ) async {
    if (event.index < 0 || event.index >= state.items.length) return;

    final oldItems = List<OrderItem>.from(state.items);
    final updated = List<OrderItem>.from(oldItems);
    final current = updated[event.index];

    if (state.isReturnInvoice == true) {
      final limit = returnLimitFor(current);
      final next = (current.availableQuantity ?? 0).toInt() + event.delta;
      if (limit <= 0 || next < 1 || next > limit) return;
      updated[event.index] = current.copyWith(
        availableQuantity: next.toDouble(),
      );
      emit(state.copyWith(items: updated, clearMessage: true));
      _applyReturnCalculation(emit);
      return;
    }

    final next = current.quantity + event.delta;
    if (next <= 0) {
      updated.removeAt(event.index);
    } else {
      updated[event.index] = current.copyWith(quantity: next);
    }

    emit(
      state.copyWith(
        items: updated,
        status: CartStatus.itemsUpdateing,
        clearMessage: true,
      ),
    );
    await _syncCalculationItems(
      oldItems: oldItems,
      newItems: updated,
      emit: emit,
    );
  }

  Future<void> _onRemoveItem(
    RemoveItemEvent event,
    Emitter<CartState> emit,
  ) async {
    if (event.index < 0 || event.index >= state.items.length) return;

    final oldItems = List<OrderItem>.from(state.items);
    final updated = List<OrderItem>.from(oldItems)..removeAt(event.index);
    emit(
      state.copyWith(
        items: updated,
        status: CartStatus.itemsUpdateing,
        clearMessage: true,
      ),
    );

    if (state.isReturn) {
      _applyReturnCalculation(emit);
      return;
    }

    await _syncCalculationItems(
      oldItems: oldItems,
      newItems: updated,
      emit: emit,
    );
  }

  bool _areAddonsEqual(
    List<AdditiveModel> addons1,
    List<AdditiveModel> addons2,
  ) {
    if (addons1.length != addons2.length) return false;
    final left = addons1.map((a) => a.id).toList()..sort();
    final right = addons2.map((a) => a.id).toList()..sort();
    for (var i = 0; i < left.length; i++) {
      if (left[i] != right[i]) return false;
    }
    return true;
  }

  void _onSelectPerson(SelectPersonEvent event, Emitter<CartState> emit) {
    final addresses = event.person?.personAddress ?? [];

    final selectedAddress = addresses.firstOrNull;

    emit(
      state.copyWith(
        selectedPerson: event.person,
        selectedAddress: selectedAddress,
        clearAddress: selectedAddress == null,
        clearVoucherDiscountValue: state.selectedPerson != event.person,
        clearMessage: true,
      ),
    );
  }

  Future<void> _onChangeOrderType(
    ChangeOrderTypeEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state.isReturn || state.selectedOrderType == event.orderType) {
      return;
    }

    final oldType = state.selectedOrderType;

    emit(
      state.copyWith(
        selectedOrderType: event.orderType,
        clearVoucherDiscountValue: true,
        clearMessage: true,
      ),
    );

    if (oldType == CartOrderType.DELIVERY_COMPANY ||
        event.orderType == CartOrderType.DELIVERY_COMPANY) {
      // The company flow updates item prices first.
      // _updateItemsPriceForCompanies will then rebuild the calculation cart.
      add(UpdateItemsPriceWithCompanyEvent());
      return;
    }

    if (state.items.isEmpty) {
      emit(state.copyWith(status: CartStatus.itemsUpdated, clearMessage: true));
      return;
    }

    // POS type can change the applicable size discount.
    // Rebuild all calculation lines using the new POS type.
    await _recalculate(emit);
  }

  Future<void> _onClearCartEvent(
    ClearCartEvent event,
    Emitter<CartState> emit,
  ) async {
    _returnContext = null;

    _returnLimits.clear();
    _addonReturnLimits.clear();

    emit(
      state.copyWith(
        status: CartStatus.initial,
        returnInvoiceDiscountShares: const {},
        items: [],
        isPreviousInvoice: false,
        clearMessage: true,
        errorMessage: null,
        successMessage: null,
        selectedAddress: null,
        selectedDeliveryCompany: null,
        selectedDiscountType: null,
        selectedDeliveryMan: null,
        selectedOrderType: null,
        clearActiveDiscountModel: true,
        selectedTable: null,
        selectedWaiter: null,
        restaurantPosDiscountRequest: null,
        fromBranchDateTime: null,
        customerDiscount: null,
        discountAmount: 0,
        canEdit: true,
        couponDiscountvalue: null,
        invoiceCode: null,
        invoiceId: null,
        voucherId: null,
        restoredInvoiceDate: null,
        justRestored: false,
        orderNumber: 0,
        isPending: false,
        clearVoucherDiscountValue: true,
        clearCustomerDiscount: true,
        clearRestaurantPosDiscountRequest: true,
        clearInvoiceId: true,
        clearCart: true,
        clearCalculationCart: true,
        clearCalculationResult: true,
        isReturnInvoice: false,
        // SaveTableData: null,
      ),
    );
  }

  Future<void> _onHoldOrder(
    HoldOrderEvent event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(status: CartStatus.pindingLoading, clearMessage: true));
    final editRequest = state.items.toEditItemOfListRequests(
      vatRatio: state.settingsModel?.vat?.vatDefaultValue ?? 0,
      posTypeId: state.selectedOrderType.apiValue,
      toHold: true,
    );
    await editListOfItemUsecase(
      EditListOfItemsRequest(
        cardId: state.calculationCartId ?? "",
        items: editRequest,
      ),
    );
    if (state.voucherData != null) {
      await removeVoucherUseCase(cartId: state.calculationCartId ?? "");
    }
    final response = await savePendingRestaurantPosInvoiceUseCase(
      event.request,
    );
    response.when(
      success: (data) {
        if (data.result == 1) {
          emit(
            state.copyWith(
              status: CartStatus.pindingSuccess,
              successMessage: data.errorMessageAr,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: CartStatus.pindingFailure,
              errorMessage: data.errorMessageAr,
            ),
          );
        }
      },
      failure: (errorHandler) {
        emit(
          state.copyWith(
            status: CartStatus.pindingFailure,
            errorMessage: errorHandler.apiErrorModel.errorMessageAr,
          ),
        );
      },
    );
  }

  Future<void> _saveTableOrder(
    SaveTableOrderEvent event,
    Emitter<CartState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CartStatus.saveDineInInvoiceLoading,
        clearMessage: true,
      ),
    );
    final response = await saveBookingTableRestaurantPosInvoiceUseCase(
      event.request,
    );
    response.when(
      success: (data) {
        if (data.result == 1) {
          emit(
            state.copyWith(
              status: CartStatus.saveDineInInvoiceSuccess,
              successMessage: data.errorMessageAr,
              saveTableData: data.data,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: CartStatus.saveDineInInvoiceFailure,
              errorMessage: data.errorMessageAr,
            ),
          );
        }
      },
      failure: (errorHandler) {
        emit(
          state.copyWith(
            status: CartStatus.saveDineInInvoiceFailure,
            errorMessage: errorHandler.apiErrorModel.errorMessageAr,
          ),
        );
      },
    );
  }

  Future<void> _onInvoiceReport(
    GetInvoiceReportEvent event,
    Emitter<CartState> emit,
  ) async {
    emit(
      state.copyWith(status: CartStatus.invoiceReportLoading, isLoading: true),
    );
    try {
      final response = await getInvoiceReportUseCase(request: event.request);
      response.when(
        success: (data) {
          if (data?.result != null && data!.result != 0) {
            emit(
              state.copyWith(
                status: CartStatus.invoiceReportSuccess,
                invoiceReportResponse: data,
                isLoading: false,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: CartStatus.invoiceReportFailure,
                errorMessage: data?.errorMessageAr ?? 'فشل استرجاع التقرير',
                isLoading: false,
              ),
            );
          }
        },
        failure: (err) {
          emit(
            state.copyWith(
              status: CartStatus.invoiceReportFailure,
              errorMessage:
                  err.apiErrorModel.errorMessageAr ?? 'خطأ في الاتصال بالخادم',
              isLoading: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CartStatus.invoiceReportFailure,
          errorMessage: 'حدث خطأ غير متوقع أثناء استرجاع التقرير',
          isLoading: false,
        ),
      );
    }
  }

  Future<void> _addPosClient(
    AddPosClientEvent event,
    Emitter<CartState> emit,
  ) async {
    try {
      emit(state.copyWith(status: CartStatus.loading, clearMessage: true));
      final response = await addPosClientUseCase(request: event.request);
      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                status: CartStatus.success,
                successMessage: data.errorMessageAr,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: CartStatus.failure,
                errorMessage: data.errorMessageAr,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              status: CartStatus.failure,
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(status: CartStatus.failure, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _updatePosClient(
    UpdatePosClientEvent event,
    Emitter<CartState> emit,
  ) async {
    try {
      emit(state.copyWith(status: CartStatus.loading, clearMessage: true));
      final response = await updatePosClientUseCase(request: event.request);
      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                status: CartStatus.success,
                successMessage: data.errorMessageAr,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: CartStatus.failure,
                errorMessage: data.errorMessageAr,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              status: CartStatus.failure,
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(status: CartStatus.failure, errorMessage: e.toString()),
      );
    }
  }

  FutureOr<void> _onLoadDynamicDiscounts(
    LoadDynamicDiscountsEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state.justRestored || state.isPending) return;

    emit(state.copyWith(clearDynamicDiscountsError: true));
    try {
      final response = await getDynamicInvoiceDiscountUseCase();
      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                activeDiscounts: checkAvailability(data.data),
                clearDynamicDiscountsError: true,
                clearMessage: true,
              ),
            );
          } else {
            emit(
              state.copyWith(
                dynamicDiscountsErrorMessage:
                    data.errorMessageAr ?? 'فشل في تحميل الخصومات',
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              dynamicDiscountsErrorMessage:
                  errorHandler.apiErrorModel.errorMessageAr ??
                  'خطأ في تحميل الخصومات',
            ),
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(dynamicDiscountsErrorMessage: e.toString()));
    }
  }

  List<DynamicDiscountModel> checkAvailability(
    List<DynamicDiscountModel>? data,
  ) {
    if (data == null || data.isEmpty) return [];

    final now = DateTime.now();
    final activeDiscounts = <DynamicDiscountModel>[];

    for (final d in data) {
      final discount = d.discount;
      if (discount == null) continue;

      final startDate = discount.startDate;
      final endDate = discount.endDate;

      if (startDate != null && endDate != null) {
        final today = DateTime(now.year, now.month, now.day);
        final start = DateTime(startDate.year, startDate.month, startDate.day);
        final end = DateTime(endDate.year, endDate.month, endDate.day);

        if (today.isBefore(start) || today.isAfter(end)) {
          continue;
        }
      }

      final startTime = discount.startTime;
      final endTime = discount.endTime;

      if (startTime != null && endTime != null) {
        final currentMinutes = now.hour * 60 + now.minute;
        final startMinutes = startTime.hour * 60 + startTime.minute;
        final endMinutes = endTime.hour * 60 + endTime.minute;

        if (currentMinutes < startMinutes || currentMinutes > endMinutes) {
          continue;
        }
      }

      activeDiscounts.add(d);
    }

    return activeDiscounts;
  }

  Future<void> _onApplyDiscount(
    ApplyDiscountEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state.isReturn) return;
    emit(
      state.copyWith(
        restaurantPosDiscountRequest: event.restaurantPosDiscountRequest,
        selectedDiscountType: DiscountTypeEnum.direct,
        clearVoucherDiscountValue: true,
        clearMessage: true,
      ),
    );
    if (!await _syncInvoiceLevel(emit)) {
      emit(state.copyWith(clearRestaurantPosDiscountRequest: true));
    }
  }

  Future<void> _onClearDiscount(
    ClearDiscountEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state.isReturn) return;
    emit(
      state.copyWith(
        clearRestaurantPosDiscountRequest: true,
        discountAmount: 0,
        clearMessage: true,
      ),
    );
    await _syncInvoiceLevel(emit);
  }

  Future<void> _onClearVoucher(
    ClearVoucherDiscountEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state.isReturn) return;
    emit(state.copyWith(clearVoucherDiscountValue: true, clearMessage: true));
    await _syncInvoiceLevel(emit);
  }

  Future<void> _onApplyVoucherDiscount(
    ApplyVoucherDiscountEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state.isReturn) return;
    final response = await checkVoucherUseCase(event.request);

    final voucher = response.when(
      success: (d) => d.result == 1 ? d.data : null,
      failure: (_) => null,
    );
    if (voucher == null) {
      final msg = response.when(
        success: (d) => d.errorMessageAr,
        failure: (e) => e.apiErrorModel.errorMessageAr,
      );
      emit(
        state.copyWith(
          clearVoucherDiscountValue: true,
          status: CartStatus.failure,
          errorMessage: msg,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        selectedDiscountType: DiscountTypeEnum.coupon,
        voucherData: voucher,
        clearRestaurantPosDiscountRequest: true,
        clearMessage: true,
      ),
    );
    if (!await _syncInvoiceLevel(emit)) {
      emit(
        state.copyWith(clearVoucherDiscountValue: true),
      ); // server rejected it
    }
  }

  Future<void> _ensureCalculationCart(Emitter<CartState> emit) async {
    final id = state.calculationCartId;
    if (id != null && id.isNotEmpty) return;

    // A lazily created cart must use the same fresh system + user settings.
    // This runs only when no calculation cart exists.
    await _refreshSettings(emit);

    final cartId = await openNewCalculationCartUseCase(_openCartRequest());
    _resetCalculationSyncState();
    _serverSnapshotValid = true; // Newly opened calculation carts are empty.
    emit(
      state.copyWith(
        calculationCartId: cartId,
        calculationResult: const CalculationResult(),
      ),
    );
  }
  // ---------------- Preview (customization sheet) ----------------

  Future<String?> openPreviewCart() async {
    try {
      return await openNewCalculationCartUseCase(_openCartRequest());
    } catch (e) {
      return null;
    }
  }

  Future<ItemLinePreview?> previewLine(String cartId, OrderItem draft) async {
    try {
      CalculationResult? result = await clearCalculationItemsUseCase(cartId);
      for (final r in state.calculationRequestsFor(draft, 0, cartId)) {
        final response = await addCalculationItemUseCase(request: r);
        result = response?.mergeChangedItems(result);
      }
      if (result == null) return null;
      return state.linePreviewFrom(draft, result);
    } catch (e) {
      return null; // the sheet falls back to the local calculation
    }
  }

  Future<void> discardPreviewCart(String cartId) async {
    try {
      await removeCalculationCartUseCase(cartId);
    } catch (e) {}
  }

  OpenNewCartRequest _openCartRequest() {
    final s = state.settingsModel;
    final discountOn =
        (s?.posRestaurant?.activeDiscount ?? false) ||
        state.mode.ignoresActiveDiscountSetting;
    final canAddDiscount =
        (state.userSettingModel?.settings.posOtherSettings.posAddDiscount ??
            false) ||
        state.mode.ignoresActiveDiscountSetting;
    return OpenNewCartRequest(
      empId: ApiConstants.empId ?? 0,
      companyName: RestaurantConstants.appName,
      priceIncludeVAT: state.mode.priceIncludesVat(state), // same VAT mode
      applyVAT: s?.vat?.vatActive ?? false,
      vatRatio: s?.vat?.vatDefaultValue ?? 0,
      applyTobaccoTax: s?.vat?.toppacoTaxActive ?? false,
      systemApplyDiscount: discountOn,
      userCanAddDiscount: canAddDiscount,
      decimalCount: s?.other?.decimals ?? 2,
    );
  }

  // Future<void> _discardCalculationCart(Emitter<CartState> emit) async {
  //   final id = state.calculationCartId;
  //   if (id == null || id.isEmpty) {
  //     _resetCalculationSyncState();
  //     return;
  //   }
  //   try {
  //     await removeCalculationCartUseCase(id);
  //   } catch (e) {
  //     log('Failed to remove calculation cart: $e');
  //   }
  //   _resetCalculationSyncState();
  //   emit(
  //     state.copyWith(clearCalculationCart: true, clearCalculationResult: true),
  //   );
  // }

  double get _calculationServiceValue => state.isDeliveryOrder
      ? (state.settingsModel?.posRestaurant?.deliveryCost ?? 0.0)
      : state.selectedOrderType == CartOrderType.DINE_IN
      ? (state.selectedTable?.serviceRatio ?? 0.0)
      : 0.0;

  String _posTypeKey() =>
      '${state.selectedOrderType.apiValue}|${_calculationServiceValue.toStringAsFixed(4)}';

  Future<CalculationResult?> _syncPosType(
    String cartId, {
    List<OrderItem>? itemsToUpdate,
    List<DynamicDiscountModel>? activeDiscounts,
  }) async {
    final key = _posTypeKey();

    if (_serverPosKey == key) {
      return state.calculationResult;
    }

    final posTypeId = state.selectedOrderType.apiValue;

    log(
      'Syncing POS type: $posTypeId '
      'with service value: ${state.selectedTable?.serviceRatio}',
    );

    final result = await setPosTypeUseCase(
      SetPosTypeRequest(
        cartId: cartId,
        posType: posTypeId,
        serviceValue: _calculationServiceValue,
      ),
    );

    // Re-apply POS-type-scoped item discounts after changing the POS type.
    // Items that have size discounts configured for other POS types must be
    // explicitly edited with zero discount when the new type has no match.
    var updatedResult = result;
    final existingItems = itemsToUpdate ?? state.items;

    final itemsWithPosTypeDiscounts = existingItems
        .where(
          (item) =>
              item.selectedSize?.discounts?.any(
                (entry) => entry?.discount != null,
              ) ==
              true,
        )
        .toList();

    if (itemsWithPosTypeDiscounts.isNotEmpty) {
      final editRequests = itemsWithPosTypeDiscounts.toEditItemOfListRequests(
        posTypeId: posTypeId,
        vatRatio: state.settingsModel?.vat?.vatDefaultValue ?? 0.0,
      );

      if (editRequests.isNotEmpty) {
        final editResponse = await editListOfItemUsecase(
          EditListOfItemsRequest(cardId: cartId, items: editRequests),
        );
        updatedResult = editResponse.mergeChangedItems(updatedResult);
      }
    }

    // Check whether the current POS Type has an applicable invoice discount.
    final hasDiscountForCurrentPosType = activeDiscounts?.isNotEmpty == true
        ? activeDiscounts!.any(
            (item) => item.discount != null && item.posTypeId == posTypeId,
          )
        : state.activeDiscounts.any(
            (item) => item.discount != null && item.posTypeId == posTypeId,
          );

    // Apply the matching invoice discount, or explicitly clear the old one.
    updatedResult =
        await _applyInvoiceLevel(
          cartId,
          previousResult: updatedResult,
          forceZeroDiscount: !hasDiscountForCurrentPosType,
        ) ??
        updatedResult;

    _serverPosKey = key;
    return updatedResult.mergeChangedItems(state.calculationResult);
  }

  String? _currentVoucherKey() {
    final s = state;
    if (!s.mode.allowsVoucher ||
        s.selectedDiscountType != DiscountTypeEnum.coupon ||
        s.voucherData?.voucherCode == null) {
      return null;
    }
    final v = s.voucherData!;
    return [
      v.voucherCode,
      v.discountNatural,
      v.discountValue,
      v.minimumCharge,
      v.maximumDiscountValue,
    ].join('|');
  }

  /// Pending restored invoice discounts are always automatic in Calculation API.
  ///
  /// This override is deliberately limited to Pending invoices:
  /// - Previous invoices keep their saved behavior.
  /// - Return invoices keep their per-item return discount behavior.
  /// - New invoices keep the selected discount source behavior.
  /// The discount value, natural, minimum and maximum are never modified.
  ({double value, int natural, bool isAuto, double min, double max})
  _effectiveInvoiceDiscountForCalculation(
    ({double value, int natural, bool isAuto, double min, double max}) discount,
  ) {
    final isRestoredPendingInvoice =
        state.isPending && !state.isPreviousInvoice && !state.isReturn;

    if (!isRestoredPendingInvoice || discount.value <= 0) {
      return discount;
    }

    return (
      value: discount.value,
      natural: discount.natural,
      isAuto: true,
      min: discount.min,
      max: discount.max,
    );
  }

  String _currentInvoiceDiscountKey() {
    final d = _effectiveInvoiceDiscountForCalculation(
      state.invoiceDiscountForCalculation,
    );
    return [d.natural, d.value, d.isAuto, d.min, d.max].join('|');
  }

  Future<CalculationResult?> _setInvoiceDiscount(
    String cartId,
    ({double value, int natural, bool isAuto, double min, double max}) d,
    CalculationResult? previous,
  ) async {
    final effectiveDiscount = _effectiveInvoiceDiscountForCalculation(d);
    final request = SetDiscountOnTotalRequest(
      cartId: cartId,
      discountNatural: effectiveDiscount.natural,
      discountValue: effectiveDiscount.value,
      isAutoDiscount: effectiveDiscount.isAuto,
      minimumCharge: effectiveDiscount.min,
      maxDiscount: effectiveDiscount.max,
    );
    log(
      "max discount : ${effectiveDiscount.max} , request : ${request.toJson()} ",
    );
    final response = await setDiscountOnTotalUseCase(request);
    _serverInvoiceKey = _currentInvoiceDiscountKey();
    return response.mergeChangedItems(previous);
  }

  /// Syncs invoice-level settings only when their configuration actually changes.
  /// Item edits do not need to resend an unchanged voucher/discount configuration.
  Future<CalculationResult?> _applyInvoiceLevel(
    String cartId, {
    CalculationResult? previousResult,
    bool forceZeroDiscount = false,
  }) async {
    var result = previousResult ?? state.calculationResult;

    final voucherKey = _currentVoucherKey();

    final invoiceDiscount = _effectiveInvoiceDiscountForCalculation(
      state.invoiceDiscountForCalculation,
    );

    final invoiceKey = _currentInvoiceDiscountKey();

    // Voucher has priority over invoice discount.
    if (voucherKey != null) {
      if (forceZeroDiscount ||
          (_serverInvoiceKey != null && _serverInvoiceKey != 'none')) {
        result = await _setInvoiceDiscount(cartId, (
          value: 0,
          natural: DiscountNatural.ratio,
          isAuto: false,
          min: 0,
          max: 0,
        ), result);
      }

      if (_serverVoucherKey != voucherKey) {
        if (_serverVoucherKey != null) {
          final removed = await removeVoucherUseCase(cartId: cartId);
          result = removed.mergeChangedItems(result);
        }

        final voucher = state.voucherData!;

        final response = await addVoucherUseCase(
          AddVoucherRequest(
            cartId: cartId,
            voucherId: voucher.voucherCode!,
            discountNatural: voucher.discountNatural == 1
                ? DiscountNatural.ratio
                : DiscountNatural.value,
            voucherValue: voucher.discountValue ?? 0,
            minimumCharge: voucher.minimumCharge ?? 0,
            maximumDiscount: voucher.maximumDiscountValue ?? 0,
          ),
        );

        result = response.mergeChangedItems(result);
        _serverVoucherKey = voucherKey;
      }

      _serverInvoiceKey = 'none';
      return result;
    }

    // Remove the previous voucher when no voucher is selected.
    if (_serverVoucherKey != null) {
      final removed = await removeVoucherUseCase(cartId: cartId);
      result = removed.mergeChangedItems(result);
      _serverVoucherKey = null;
    }

    final hasInvoiceDiscount = invoiceDiscount.value > 0;

    final wasInvoiceDiscount =
        _serverInvoiceKey != null && _serverInvoiceKey != 'none';

    if (forceZeroDiscount) {
      // Explicitly clear the previous invoice discount for the new POS type.
      result = await _setInvoiceDiscount(cartId, (
        value: 0,
        natural: DiscountNatural.ratio,
        isAuto: false,
        min: 0,
        max: 0,
      ), result);

      _serverInvoiceKey = invoiceKey;
      return result;
    }

    if (_serverInvoiceKey != invoiceKey) {
      if (hasInvoiceDiscount || wasInvoiceDiscount) {
        result = await _setInvoiceDiscount(cartId, invoiceDiscount, result);
      } else {
        // No invoice discount: update the local server snapshot.
        _serverInvoiceKey = invoiceKey;
      }
    }

    return result;
  }

  void _resetCalculationSyncState() {
    _serverPosKey = null;
    _serverInvoiceKey = null;
    _serverVoucherKey = null;
    _serverSnapshotValid = false;
  }

  EditCalculationItemRequest _toEditRequest(AddCalculationItemRequest request) {
    return EditCalculationItemRequest(
      cartId: request.cartId,
      transactionId: request.transactionId,
      quantity: request.quantity,
      unitPrice: request.unitPrice,
      vatRatio: request.vatRatio,
      itemDiscount: request.itemDiscount,
      discountNatural: request.discountNatural,
      minimumCharge: request.minimumCharge,
      maximumDiscount: request.maximumDiscount,
      isAutoDiscount: request.isAutoDiscount,
    );
  }

  bool _sameCalculationRequest(
    AddCalculationItemRequest a,
    AddCalculationItemRequest b,
  ) {
    return a.itemId == b.itemId &&
        a.quantity == b.quantity &&
        a.unitPrice == b.unitPrice &&
        a.vatRatio == b.vatRatio &&
        a.discountNatural == b.discountNatural &&
        a.itemDiscount == b.itemDiscount &&
        a.minimumCharge == b.minimumCharge &&
        a.maximumDiscount == b.maximumDiscount &&
        a.isAutoDiscount == b.isAutoDiscount &&
        a.itemTypeId == b.itemTypeId &&
        a.isTobacco == b.isTobacco &&
        a.parentTransactionId == b.parentTransactionId;
  }

  Future<CalculationResult?> _removeCalculationLine(
    String cartId,
    String transactionId,
    CalculationResult? previous,
  ) async {
    final response = await removeCalculationItemUsecase(
      request: RemoveItemRequest(cartId: cartId, transactionId: transactionId),
    );
    return response?.mergeChangedItems(previous) ?? previous;
  }

  bool _canEditCalculationRequest(
    AddCalculationItemRequest oldRequest,
    AddCalculationItemRequest newRequest,
  ) {
    return oldRequest.itemId == newRequest.itemId &&
        oldRequest.itemTypeId == newRequest.itemTypeId &&
        oldRequest.isTobacco == newRequest.isTobacco &&
        oldRequest.parentTransactionId == newRequest.parentTransactionId;
  }

  Future<void> _syncCalculationItems({
    required List<OrderItem> oldItems,
    required List<OrderItem> newItems,
    required Emitter<CartState> emit,
    bool syncPosType = false,
  }) async {
    if (state.isReturn) {
      emit(state.copyWith(status: CartStatus.itemsUpdated));
      return;
    }

    emit(state.copyWith(status: CartStatus.itemsUpdateing, clearMessage: true));

    try {
      if (!_serverSnapshotValid || (state.calculationCartId?.isEmpty ?? true)) {
        await _recalculate(emit, itemsToUpdate: oldItems);
        // Stop only if recalculation failed or the snapshot is still invalid.
        if (!_serverSnapshotValid ||
            state.calculationCartId == null ||
            state.calculationCartId!.isEmpty) {
          return;
        }
      }
      final cartId = state.calculationCartId!;

      var result = state.calculationResult;

      if (syncPosType || _serverPosKey != _posTypeKey()) {
        result = await _syncPosType(cartId, itemsToUpdate: oldItems) ?? result;
      }

      // Build old requests.
      final oldRequests = <String, AddCalculationItemRequest>{};

      for (var i = 0; i < oldItems.length; i++) {
        for (final request in state.calculationRequestsFor(
          oldItems[i],
          i,
          cartId,
        )) {
          oldRequests[request.transactionId] = request;
        }
      }

      // Build new requests.
      final newRequests = <String, AddCalculationItemRequest>{};

      for (var i = 0; i < newItems.length; i++) {
        for (final request in state.calculationRequestsFor(
          newItems[i],
          i,
          cartId,
        )) {
          newRequests[request.transactionId] = request;
        }
      }

      final removedIds = <String>[];
      final addedRequests = <AddCalculationItemRequest>[];
      final editedRequests = <AddCalculationItemRequest>[];

      // Detect additions, edits, replacements and deletions.
      for (final entry in oldRequests.entries) {
        final transactionId = entry.key;
        final oldRequest = entry.value;
        final newRequest = newRequests[transactionId];

        if (newRequest == null) {
          removedIds.add(transactionId);
          continue;
        }

        if (!_canEditCalculationRequest(oldRequest, newRequest)) {
          // Identity or parent changed:
          // Remove old row and add the new row with its transaction ID.
          removedIds.add(transactionId);
          addedRequests.add(newRequest);
          continue;
        }

        if (!_sameCalculationRequest(oldRequest, newRequest)) {
          editedRequests.add(newRequest);
        }
      }

      // Find completely new rows.
      for (final entry in newRequests.entries) {
        if (!oldRequests.containsKey(entry.key)) {
          addedRequests.add(entry.value);
        }
      }

      // 1. Remove deleted/replaced children before their parents.
      removedIds.sort((a, b) {
        final aChild =
            (oldRequests[a]?.parentTransactionId?.isNotEmpty ?? false) ? 0 : 1;

        final bChild =
            (oldRequests[b]?.parentTransactionId?.isNotEmpty ?? false) ? 0 : 1;

        return aChild.compareTo(bChild);
      });

      for (final id in removedIds) {
        result = await _removeCalculationLine(cartId, id, result);
      }

      // 2. Edit existing rows.
      for (final request in editedRequests) {
        final response = await editCalculationItemUseCase(
          _toEditRequest(request),
        );

        result = response.mergeChangedItems(result);
      }

      // 3. Add new rows.
      // Parent items must be added before their additives.
      addedRequests.sort((a, b) {
        final aChild = (a.parentTransactionId?.isNotEmpty ?? false) ? 1 : 0;

        final bChild = (b.parentTransactionId?.isNotEmpty ?? false) ? 1 : 0;

        return aChild.compareTo(bChild);
      });

      for (final request in addedRequests) {
        final response = await addCalculationItemUseCase(request: request);

        result = response?.mergeChangedItems(result) ?? result;
      }

      // Remove only rows that were actually deleted.
      // Replaced rows have the same transaction ID and must remain.
      final deletedIds = removedIds
          .where((id) => !newRequests.containsKey(id))
          .toSet();

      if (deletedIds.isNotEmpty && result != null) {
        result = result.copyWith(
          items: result.items
              .where((item) => !deletedIds.contains(item.transactionID))
              .toList(),
        );
      }

      result =
          await _applyInvoiceLevel(cartId, previousResult: result) ?? result;

      _serverSnapshotValid = true;

      emit(
        state.copyWith(
          calculationResult: result,
          status: CartStatus.itemsUpdated,
          clearMessage: true,
        ),
      );
    } catch (e) {
      _resetCalculationSyncState();

      emit(state.copyWith(status: CartStatus.failure, errorMessage: _msg(e)));
    }
  }

  /// Initial synchronization for a restored invoice/new server cart only.
  /// Normal add/edit/remove operations use _syncCalculationItems incrementally.
  Future<void> _recalculate(
    Emitter<CartState> emit, {
    List<OrderItem>? changedItems,
    List<OrderItem>? itemsToUpdate,
  }) async {
    emit(state.copyWith(status: CartStatus.itemsUpdateing, clearMessage: true));

    try {
      await _ensureCalculationCart(emit);

      final cartId = state.calculationCartId!;
      final posTypeId = state.selectedOrderType.apiValue;

      // Sync POS type first.
      var result = await _syncPosType(cartId, itemsToUpdate: itemsToUpdate);
      // Check whether a dynamic discount exists for the selected POS type.
      final hasDiscountForCurrentPosType = state.activeDiscounts.any(
        (item) => item.discount != null && item.posTypeId == posTypeId,
      );

      if (changedItems?.isNotEmpty == true) {
        final editRequests = changedItems!.toEditItemOfListRequests(
          posTypeId: posTypeId,
          vatRatio: state.settingsModel?.vat?.vatDefaultValue ?? 0.0,
        );

        if (editRequests.isNotEmpty) {
          final response = await editListOfItemUsecase(
            EditListOfItemsRequest(cardId: cartId, items: editRequests),
          );

          result = response.mergeChangedItems(result);
        }
      }

      // Reset cached settings before applying the final configuration.
      _serverInvoiceKey = null;
      _serverVoucherKey = null;

      // IMPORTANT: Apply the POS-type discount condition here too.
      result =
          await _applyInvoiceLevel(
            cartId,
            previousResult: result,
            forceZeroDiscount: !hasDiscountForCurrentPosType,
          ) ??
          result;

      _serverSnapshotValid = true;

      emit(
        state.copyWith(
          calculationResult: result,
          status: CartStatus.itemsUpdated,
          clearMessage: true,
        ),
      );
    } catch (e) {
      _resetCalculationSyncState();

      emit(state.copyWith(status: CartStatus.failure, errorMessage: _msg(e)));
    }
  }
  // Future<void> _recalculate(
  //   Emitter<CartState> emit, {
  //   List<OrderItem>? changedItems,
  // }) async {
  //   emit(state.copyWith(status: CartStatus.itemsUpdateing, clearMessage: true));

  //   try {
  //     // Always start from a fresh, empty server cart
  //     // emit(state.copyWith(clearCalculationCart: true));
  //     await _ensureCalculationCart(emit);
  //     final cartId = state.calculationCartId!;

  //     CalculationResult? result = await setPosTypeUseCase(
  //       SetPosTypeRequest(
  //         cartId: cartId,
  //         posType: state.selectedOrderType.apiValue,
  //         serviceValue: _calculationServiceValue,
  //       ),
  //     );
  //     _serverPosKey = _posTypeKey();

  //     for (var i = 0; i < state.items.length; i++) {
  //       for (final request in state.calculationRequestsFor(
  //         state.items[i],
  //         i,
  //         cartId,
  //       )) {
  //         final response = await addCalculationItemUseCase(request: request);
  //         result = response?.mergeChangedItems(result) ?? result;
  //       }
  //     }

  //     result =
  //         await _applyInvoiceLevel(cartId, previousResult: result) ?? result;
  //     _serverSnapshotValid = true;

  //     emit(
  //       state.copyWith(
  //         calculationResult: result,
  //         status: CartStatus.itemsUpdated,
  //         clearMessage: true,
  //       ),
  //     );
  //   } catch (e) {
  //     _resetCalculationSyncState();
  //     emit(state.copyWith(status: CartStatus.failure, errorMessage: _msg(e)));
  //   }
  // }

  /// Only the invoice-level discount/voucher changed. Returns false on failure.
  Future<bool> _syncInvoiceLevel(Emitter<CartState> emit) async {
    if (state.items.isEmpty) return true;
    if (state.calculationCartId == null ||
        state.calculationCartId!.isEmpty ||
        !_serverSnapshotValid) {
      await _recalculate(emit);
      return state.status != CartStatus.failure;
    }

    emit(state.copyWith(status: CartStatus.itemsUpdateing, clearMessage: true));
    try {
      final result = await _applyInvoiceLevel(
        state.calculationCartId!,
        previousResult: state.calculationResult,
      );
      emit(
        state.copyWith(
          calculationResult: result ?? state.calculationResult,
          status: CartStatus.itemsUpdated,
          clearMessage: true,
        ),
      );
      return true;
    } catch (e) {
      emit(state.copyWith(status: CartStatus.failure, errorMessage: _msg(e)));
      return false;
    }
  }

  Future<void> _onSelectTable(
    SelectCartTableEvent event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(selectedTable: event.table, clearMessage: true));
    if (state.selectedOrderType == CartOrderType.DINE_IN &&
        state.items.isNotEmpty &&
        !state.isReturn) {
      emit(state.copyWith(status: CartStatus.itemsUpdateing));
      try {
        final cartId = state.calculationCartId;
        if (cartId == null || cartId.isEmpty) {
          await _recalculate(emit);
          return;
        }
        if (!_serverSnapshotValid) {
          await _recalculate(emit);
          return;
        }
        final posResult = await _syncPosType(cartId);
        final invoiceResult = await _applyInvoiceLevel(
          cartId,
          previousResult: posResult,
        );
        emit(
          state.copyWith(
            calculationResult:
                invoiceResult ?? posResult ?? state.calculationResult,
            status: CartStatus.itemsUpdated,
            clearMessage: true,
          ),
        );
      } catch (e) {
        emit(state.copyWith(status: CartStatus.failure, errorMessage: _msg(e)));
      }
    }
  }

  /// Gives the item (and its addon groups) ids that exist nowhere else in the
  /// cart. Return invoices keep the server ids untouched.
  OrderItem _withUniqueTransactionIds(OrderItem item, {int? ignoreIndex}) {
    if (state.isReturn) return item;

    final used = <String>{};
    for (var i = 0; i < state.items.length; i++) {
      if (i == ignoreIndex) continue;
      final it = state.items[i];
      used.add(it.transactionId);
      for (final a in it.addons) {
        final t = a.transactionId;
        if (t != null && t.isNotEmpty) used.add(t);
      }
    }

    var parentId = item.transactionId;
    if (parentId.isEmpty || used.contains(parentId)) {
      parentId = TransactionIdGenerator.next(used);
    }
    used.add(parentId);

    final perAddon = <String, String>{};
    final addons = <AdditiveModel>[];
    for (final a in item.addons) {
      final tx = perAddon.putIfAbsent(a.id, () {
        final old = a.transactionId;
        final id = (old != null && old.isNotEmpty && !used.contains(old))
            ? old
            : TransactionIdGenerator.next(used);
        used.add(id);
        return id;
      });
      addons.add(a.copyWith(transactionId: tx, parentTransactionId: parentId));
    }
    return item.copyWith(transactionId: parentId, addons: addons);
  }

  // helpers
  ReturnInvoiceContext _buildReturnContext(RestoredCartData data) {
    final o = data.calculationResult;
    final s = state.settingsModel;
    var vatRatio = (s?.vat?.vatActive ?? false)
        ? (s?.vat?.vatDefaultValue ?? 0).toDouble()
        : 0.0;
    final originalVat = o?.totalVAT ?? 0.0;
    final withoutVat = o?.totalWithoutVAT ?? 0.0;
    // لو الإعدادات مش محمّلة نستنتج النسبة من الفاتورة الأصلية
    if (vatRatio <= 0 && originalVat > 0 && withoutVat > 0) {
      vatRatio = originalVat / withoutVat * 100;
    }

    final base = (o?.totalOfItems ?? 0.0) - (o?.totalDiscount ?? 0.0);
    final dineInRatio = (o?.dineInCost ?? 0.0) > 0 && base > 0
        ? o!.dineInCost / base * 100
        : 0.0;

    final invoiceDiscount = data.invoiceDiscount;
    final invoiceDiscountIsPercentage = invoiceDiscount?.discountNatural == 1;

    return ReturnInvoiceContext(
      invoiceDiscountIsVoucher: (data.voucherCode ?? '').isNotEmpty,
      invoiceDiscountValue: invoiceDiscount?.discountValue ?? 0.0,
      invoiceDiscountIsPercentage: invoiceDiscountIsPercentage,
      maxDiscountValue: invoiceDiscount?.maxDiscountValue ?? 0.0,
      originalInvoiceItemsTotal: o?.totalOfItems ?? 0.0,
      deliveryCost: data.deliveryCost ?? o?.deliveryCost ?? 0.0,
      dineInRatio: dineInRatio,
      applyVat: originalVat > 0,
      vatRatio: vatRatio,
      decimals: s?.other?.decimals ?? 2,
    );
  }

  void _applyReturnCalculation(Emitter<CartState> emit) {
    final ctx = _returnContext;
    emit(
      state.copyWith(
        calculationResult: ctx == null
            ? null
            : state.calculateReturnResult(ctx),
        status: CartStatus.itemsUpdated,
        clearMessage: true,
      ),
    );
  }

  // change Delivery Cost
  Future<void> _onChecngeDeliveryCoast(
    ChangeDeliveryCostEvent event,
    Emitter<CartState> emit,
  ) async {
    final response = await setPosTypeUseCase(
      SetPosTypeRequest(
        cartId: state.calculationCartId ?? "",
        posType: CartOrderType.DELIVERY.apiValue,
        serviceValue: event.coast,
      ),
    );
    emit(state.copyWith(calculationResult: response));
  }
}
