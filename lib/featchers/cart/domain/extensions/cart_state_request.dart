part of '../../presentation/bloc/cart_state.dart';

extension CartStateRequest on CartState {
  SaveRestaurantPosInvoiceRequest toSaveRestaurantPosInvoiceRequest(
    bool isHold,
  ) {
    final discountInfo = _resolveInvoiceDiscountForRequest();

    return SaveRestaurantPosInvoiceRequest(
      invoice: _buildInvoiceInfo(discountInfo, isHold),
      items: _buildItemRequests(isHold),
      payments: const [],
      gediaKey: '',
      cartID: calculationCartId.toString(),
    );
  }

  // ---------------------------------------------------------------------------
  // Invoice-level discount
  // ---------------------------------------------------------------------------

  ({
    RestaurantPosDiscountRequest? discount,
    int? invoiceDiscountId,
    String? voucherCode,
  })
  _resolveInvoiceDiscountForRequest() {
    RestaurantPosDiscountRequest? applied;
    int? invoiceDiscountId;
    String? voucherCode;

    switch (activeDiscountSource) {
      case DiscountSource.dynamic:
        final effective = effectiveDynamicInvoiceDiscount;
        // null => min invoice net not reached: nothing is sent.
        if (effective != null) {
          final dynamicDiscount = matchedDynamicDiscount?.discount;
          invoiceDiscountId = int.tryParse(dynamicDiscount?.id ?? '');
          applied = RestaurantPosDiscountRequest(
            // a capped percentage is sent as a fixed amount
            type: effective.capped
                ? 2
                : (dynamicDiscount?.discountType?.value ?? 0),
            value: effective.value,
          );
        }
        break;
      case DiscountSource.customer:
        applied = customerDiscount;
        break;
      case DiscountSource.manualInvoice:
        applied = restaurantPosDiscountRequest;
        break;
      case DiscountSource.size:
      case DiscountSource.manualItem:
      case DiscountSource.none:
        break;
    }

    // Voucher (never on returns: mode.allowsVoucher == false)
    if (mode.allowsVoucher &&
        applied == null &&
        selectedDiscountType == DiscountTypeEnum.coupon &&
        voucherData != null) {
      voucherCode = voucherData?.voucherCode;
      applied = RestaurantPosDiscountRequest(
        type: voucherData?.discountNatural ?? 0,
        value: voucherData?.discountValue ?? 0,
      );
    }

    return (
      discount: applied,
      invoiceDiscountId: invoiceDiscountId,
      voucherCode: voucherCode,
    );
  }

  /// The `discount` field of the invoice: only manual ("direct") discounts
  /// are sent here; coupons are sent through `voucherCode`.
  RestaurantPosDiscountRequest? _discountToSend(
    RestaurantPosDiscountRequest? applied,
  ) {
    if (applied == null || applied.value == 0) return null;
    if (selectedDiscountType != DiscountTypeEnum.direct) return null;

    final settingOff = settingsModel?.posRestaurant?.activeDiscount == false;
    if (settingOff && !mode.ignoresActiveDiscountSetting) return null;

    return applied;
  }

  // ---------------------------------------------------------------------------
  // Invoice header
  // ---------------------------------------------------------------------------

  RestaurantPosInvoiceInfoRequest _buildInvoiceInfo(
    ({
      RestaurantPosDiscountRequest? discount,
      int? invoiceDiscountId,
      String? voucherCode,
    })
    discountInfo,
    bool isHold,
  ) {
    final isDelivery = selectedOrderType == CartOrderType.DELIVERY;
    final isDineIn = selectedOrderType == CartOrderType.DINE_IN;

    final deliveryCost = isDeliveryOrder
        ? calculationResult?.deliveryCost ??
              (settingsModel?.posRestaurant?.deliveryCost ?? 0.0)
        : 0.0;

    return RestaurantPosInvoiceInfoRequest(
      invoiceId: isPending ? 0 : invoiceId,
      pendingInvoiceId: invoiceId,
      postype: selectedOrderType.apiValue,
      foodTableId: isDineIn ? int.tryParse(selectedTable?.id ?? '') : null,
      waiterId: isDineIn
          ? int.tryParse(selectedWaiter?.id?.toString() ?? '')
          : null,
      deliveryManId: isDelivery
          ? int.tryParse(selectedDeliveryMan?.id?.toString() ?? '')
          : null,
      deliveryCompanyId: selectedOrderType == CartOrderType.DELIVERY_COMPANY
          ? selectedDeliveryCompany?.id
          : null,
      voucherCode: selectedDiscountType == DiscountTypeEnum.coupon
          ? discountInfo.voucherCode
          : null,
      clientId: selectedPerson?.id ?? 0,
      personAddressId: isDelivery
          ? (int.tryParse(selectedAddress?.id.toString() ?? '') ?? 0)
          : 0,
      personPhoneId: isDelivery
          ? selectedPerson?.personPhones?.firstOrNull?.id ?? 0
          : 0,
      orderReceivedTime: selectedOrderType == CartOrderType.FROMBRANCH
          ? fromBranchDateTime
          : null,
      discount: isHold ? null : _discountToSend(discountInfo.discount),
      paidAmount: grandTotal,
      totalInvoicePrice: grandTotal,
      invoiceDiscountId: discountInfo.invoiceDiscountId,
      deliveryCost: deliveryCost,
      invoiceDate: invoiceDate,
    );
  }

  // ---------------------------------------------------------------------------
  // Items
  // ---------------------------------------------------------------------------

  List<RestaurantPosInvoiceItemRequest> _buildItemRequests(bool isHold) => [
    for (var i = 0; i < items.length; i++)
      _buildItemRequest(items[i], i, isHold),
  ];

  RestaurantPosInvoiceItemRequest _buildItemRequest(
    OrderItem item,
    int index,
    bool isHold,
  ) {
    final parentTxId = _parentTxIdFor(item, index);
    final resolvedDiscount = _resolveItemDiscount(item);

    // A non-null discountId identifies an automatic/dynamic item discount.
    final isDynamicItemDiscount =
        resolvedDiscount.discountId != null && resolvedDiscount.value > 0;

    final discountRequest = resolvedDiscount.value > 0 && !isDynamicItemDiscount
        ? RestaurantPosDiscountRequest(
            type: resolvedDiscount.isPercentage ? 1 : 2,
            value: resolvedDiscount.value,
          )
        : null;

    return RestaurantPosInvoiceItemRequest(
      transactionID: parentTxId,
      itemId: item.menuItem.itemId,
      itemNameAr: item.menuItem.itemNameAr,
      itemNameEn: item.menuItem.itemNameEn,
      offerItems: item.menuItem.offersItems,
      invoiceDetailsId: item.invoiceDetailsId,
      sizeId: item.selectedSize?.sizeId ?? 0,
      quantity: mode.quantityOf(item),
      price: _unitPriceOf(item),
      notes: item.notes,
      // Manual/non-dynamic discount only.
      discount: isHold ? null : discountRequest,
      // Dynamic discount only.
      itemDiscountId: isHold || !isDynamicItemDiscount
          ? null
          : resolvedDiscount.discountId,

      additives: _buildAdditiveRequests(item, parentTxId),
    );
  }

  List<RestaurantPosItemAdditiveRequest> _buildAdditiveRequests(
    OrderItem item,
    String parentTxId,
  ) {
    final addons = <String, AdditiveModel>{};
    final counts = <String, int>{};

    for (final addon in item.addons) {
      final key =
          '${addon.id}_${addon.transactionId}_${addon.parentTransactionId}';
      addons[key] = addon;
      counts[key] = (counts[key] ?? 0) + 1;
    }

    return addons.entries.map((entry) {
      final addon = entry.value;
      return RestaurantPosItemAdditiveRequest(
        transactionID: _addonTxId(addon, parentTxId),
        parentTransactionId: _addonParentTxId(addon, parentTxId),
        additiveId: int.parse(addon.id),
        quantity: counts[entry.key]!.toDouble(),
        invoiceDetailsId: addon.invoiceDetailsId,
      );
    }).toList();
  }
}
