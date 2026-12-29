part of '../../presentation/bloc/cart_state.dart';

typedef ResolvedItemDiscount = ({
  double value,
  bool isPercentage,
  int? discountId,
  bool isAuto,
});

typedef EffectiveInvoiceDiscount = ({
  double value,
  bool isPercentage,
  bool capped,
});

const ResolvedItemDiscount _noItemDiscount = (
  value: 0.0,
  isPercentage: false,
  discountId: null,
  isAuto: false,
);

extension CartStateDiscounts on CartState {
  int get currentPosTypeId => selectedOrderType.apiValue;

  bool get manualDiscountSettingOn =>
      settingsModel?.posRestaurant?.activeDiscount ?? false;
  bool get userCanAddDiscount =>
      userSettingModel?.settings.posOtherSettings.posAddDiscount ?? false;
  // ---------------------------------------------------------------------------
  // Dynamic invoice discount
  // ---------------------------------------------------------------------------

  bool get dynamicDiscountIsActive =>
      !isPreviousInvoice &&
      // !isPending &&
      mode.allowsDynamicDiscount &&
      activeDiscounts.any((d) => d.posTypeId == currentPosTypeId);

  bool get dynamicInvoiceDiscountIsActive => dynamicDiscountIsActive;

  DynamicDiscountModel? get matchedDynamicDiscount {
    if (!dynamicInvoiceDiscountIsActive) return null;

    if (activeDiscountModel?.posTypeId == currentPosTypeId) {
      return activeDiscountModel;
    }

    return activeDiscounts
        .where((d) => d.posTypeId == currentPosTypeId)
        .firstOrNull;
  }

  EffectiveInvoiceDiscount? get effectiveDynamicInvoiceDiscount {
    if (!dynamicInvoiceDiscountIsActive) return null;

    final d = matchedDynamicDiscount?.discount;
    if (d == null) return null;

    final value = d.discountValue ?? 0.0;
    if (value <= 0) return null;

    final base = _itemsTotalBeforeDiscount;

    if (d.discountNatural == 1) {
      final maxValue = d.maxDiscountValue ?? 0.0;

      if (maxValue > 0 && base * value / 100 > maxValue) {
        return (value: maxValue, isPercentage: false, capped: true);
      }

      return (value: value, isPercentage: true, capped: false);
    }

    final minNet = d.minInvoiceNET ?? 0.0;

    if (minNet > 0 && _netOfVat(base) < minNet) {
      return null;
    }

    return (value: value, isPercentage: false, capped: false);
  }

  // Not based on calculationResult, to avoid a circular dependency.
  double get _itemsTotalBeforeDiscount =>
      items.fold(0.0, (sum, item) => sum + item.totalPriceBeforeDiscount);

  // ---------------------------------------------------------------------------
  // Customer discount
  // ---------------------------------------------------------------------------

  bool get isCustomerDiscountEditable => !dynamicInvoiceDiscountIsActive;

  bool get isCustomerDiscountApplied =>
      mode.allowsCustomerDiscount &&
      isCustomerDiscountEditable &&
      (customerDiscount?.value ?? 0) > 0;

  // ---------------------------------------------------------------------------
  // Dynamic size / item discount
  // ---------------------------------------------------------------------------

  /// Returns the dynamic size discount for the given item.
  ///
  /// The discount is resolved using:
  /// - The item's currently selected size.
  /// - The currently selected POS type.
  ///
  /// This is intentionally calculated directly instead of relying on
  /// item.discount, because automatic size discounts are not manual discounts.
  ItemDiscount? dynamicDiscountForSize(ItemSize? size) {
    // Previous and Return invoices must preserve their saved discount behavior.
    if (isPreviousInvoice || isReturn || !userCanAddDiscount) {
      return null;
    }

    // Pending invoices are allowed to use current POS size discounts.
    // Other modes must explicitly allow size discounts.
    if (!isPending && !mode.allowsSizeDiscount) {
      return null;
    }

    final discount = size?.discountForPosType(currentPosTypeId);

    if (discount == null || discount.discountValue <= 0) {
      return null;
    }

    return discount;
  }

  /// Checks whether a specific item currently has an automatic size discount.
  bool hasSizeDiscountFor(OrderItem item) {
    return dynamicDiscountForSize(item.selectedSize) != null;
  }

  /// True when at least one cart item has an applicable size discount.
  bool get hasSizeDiscount => items.any((item) => hasSizeDiscountFor(item));

  // ---------------------------------------------------------------------------
  // Manual discounts
  // ---------------------------------------------------------------------------

  /// Detects actual manual item discounts only.
  ///
  /// Automatic discounts must not be counted as manual discounts.
  /// Also, an item with an applicable size discount is not considered
  /// manually discounted, even if item.discount contains an old value.
  bool get isManualItemDiscountApplied {
    return items.any((item) {
      if (item.isAutoDiscount || item.discount <= 0) {
        return false;
      }

      return !hasSizeDiscountFor(item);
    });
  }

  bool get isManualInvoiceDiscountApplied =>
      (mode.allowsInvoiceDiscount || isReturn) &&
      !dynamicInvoiceDiscountIsActive &&
      selectedDiscountType == DiscountTypeEnum.direct &&
      (restaurantPosDiscountRequest?.value ?? 0) > 0;

  bool get isInvoiceManualDiscountEnabled =>
      mode.allowsManualDiscountEditing &&
      !dynamicInvoiceDiscountIsActive &&
      // !isCustomerDiscountApplied &&
      manualDiscountSettingOn &&
      userCanAddDiscount &&
      !isManualItemDiscountApplied;

  /// General availability of manual item discounts in the current cart.
  ///
  /// If the cart is empty, manual item discount can be enabled.
  /// If the cart has items, at least one item must be eligible for
  /// a manual discount.
  ///
  /// Use isItemManualDiscountAllowedFor(item) when checking a specific item.
  bool get isItemManualDiscountEnabled =>
      mode.allowsManualDiscountEditing &&
      !dynamicInvoiceDiscountIsActive &&
      // !isCustomerDiscountApplied &&
      manualDiscountSettingOn &&
      userCanAddDiscount &&
      !isManualInvoiceDiscountApplied &&
      (items.isEmpty || items.any(isItemManualDiscountAllowedFor));

  // ---------------------------------------------------------------------------
  // Which invoice discount source wins
  // ---------------------------------------------------------------------------

  DiscountSource get activeDiscountSource {
    if (dynamicInvoiceDiscountIsActive) {
      return DiscountSource.dynamic;
    }

    if (isCustomerDiscountApplied) {
      return DiscountSource.customer;
    }

    if (isManualInvoiceDiscountApplied) {
      return DiscountSource.manualInvoice;
    }

    if (hasSizeDiscount) {
      return DiscountSource.size;
    }

    if (isManualItemDiscountApplied) {
      return DiscountSource.manualItem;
    }

    return DiscountSource.none;
  }

  // ---------------------------------------------------------------------------
  // Per-item discount resolution
  // ---------------------------------------------------------------------------

  ResolvedItemDiscount _resolveItemDiscount(OrderItem item) {
    // 1. Dynamic size discount has the highest item-level priority.
    //
    // It is resolved directly from the selected size and current POS type.
    // It is independent of an invoice-level dynamic discount.
    final sizeDiscount = _sizeDiscountFor(item);

    if (sizeDiscount != null) {
      return sizeDiscount;
    }

    // 2. Customer discount replaces item-level discounts.
    if (isCustomerDiscountApplied) {
      return _noItemDiscount;
    }

    // 3. Manual invoice discount is calculated at invoice level.
    // Do not apply manual item discounts alongside it.
    if (isManualInvoiceDiscountApplied) {
      return _noItemDiscount;
    }

    // 4. Manual item discount.
    //
    // Important:
    // Never resolve an automatic discount stored on the item as a manual one.
    // This prevents stale automatic size discount values from being applied
    // after changing the POS type.
    if (!item.isAutoDiscount &&
        item.discount > 0 &&
        isItemManualDiscountAllowedFor(item)) {
      return (
        value: mode.itemDiscountValue(item),
        isPercentage: item.isPercentageDiscount,
        discountId: null,
        isAuto: false,
      );
    }

    return _noItemDiscount;
  }

  /// Allows dynamic size discounts even when a dynamic invoice discount
  /// is active, but keeps manual item discounts disabled in that situation.
  ///
  /// Manual discount eligibility is checked per item, not globally.
  /// Therefore, a size discount on one item does not prevent a manual
  /// discount on another item that has no applicable size discount.
  bool isItemManualDiscountAllowedFor(OrderItem item) {
    if (dynamicInvoiceDiscountIsActive ||
        isCustomerDiscountApplied ||
        isManualInvoiceDiscountApplied ||
        !manualDiscountSettingOn ||
        !userCanAddDiscount ||
        !mode.allowsManualDiscountEditing) {
      return false;
    }

    // Disable manual discount only for the item whose selected size
    // currently has an applicable automatic discount.
    return !hasSizeDiscountFor(item);
  }

  // ---------------------------------------------------------------------------
  // Resolve dynamic size discount
  // ---------------------------------------------------------------------------

  ResolvedItemDiscount? _sizeDiscountFor(OrderItem item) {
    final discount = dynamicDiscountForSize(item.selectedSize);

    if (discount == null) return null;

    final lineTotal = item.totalPriceBeforeDiscount;

    // Check minimum invoice net for the individual item.
    if (discount.minInvoiceNet > 0 &&
        _netOfVat(lineTotal) < discount.minInvoiceNet) {
      return null;
    }

    final isPercentage = discount.discountNatural == 1;
    final value = discount.discountValue;
    final discountId = int.tryParse(discount.id.toString());

    // Apply maximum discount cap.
    if (isPercentage &&
        discount.maxDiscountValue > 0 &&
        lineTotal * value / 100 > discount.maxDiscountValue) {
      return (
        value: discount.maxDiscountValue,
        isPercentage: false,
        discountId: discountId,
        isAuto: true,
      );
    }

    return (
      value: value,
      isPercentage: isPercentage,
      discountId: discountId,
      isAuto: true,
    );
  }
}
