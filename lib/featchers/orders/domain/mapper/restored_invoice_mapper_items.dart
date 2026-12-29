part of 'restored_invoice_mapper.dart';

typedef _RestoredItemsResult = ({
  List<OrderItem> items,
  List<OrderItem> changedItems,
});

typedef _RestoredItemDiscount = ({
  double value,
  bool isPercentage,
  bool isAutoDiscount,
});

_RestoredItemsResult _mapRestoredInvoiceItems(
  List<RestoredInvoiceItem> rawItems, {
  required bool isReturn,
  required List<RestaurantItem> restaurantItems,
  required int posType,
  required bool useCurrentItemData,
}) {
  final mainItemsByTransaction = <int, RestoredInvoiceItem>{};
  final addonsByParentTransaction = <int, List<RestoredInvoiceItem>>{};

  var fallbackCounter = 1;

  for (final item in rawItems) {
    final parentId = item.parentTransactionId;

    if (parentId == null || parentId == 0) {
      final transactionId =
          (item.transactionId != null && item.transactionId != 0)
          ? item.transactionId!
          : DateTime.now().microsecondsSinceEpoch + fallbackCounter++;

      mainItemsByTransaction[transactionId] = item;
    } else {
      addonsByParentTransaction.putIfAbsent(parentId, () => []).add(item);
    }
  }

  final orderItems = <OrderItem>[];
  final changedItems = <OrderItem>[];

  for (final entry in mainItemsByTransaction.entries) {
    final transactionId = entry.key;
    final item = entry.value;

    final itemId = item.itemId ?? item.item?.id ?? 0;

    // Find the current full item only when restoring a Pending invoice.
    final currentItem = useCurrentItemData
        ? _findCurrentRestaurantItem(restaurantItems, itemId)
        : null;

    // Find the current size using the saved invoice size ID.
    final currentSize = currentItem == null
        ? null
        : _findCurrentItemSize(currentItem, item.sizeId ?? item.size?.id);

    // Use current size data when available; otherwise use saved invoice data.
    final selectedSize = currentSize ?? _buildSavedItemSize(item);

    final restaurantItem =
        currentItem ?? _buildSavedRestaurantItem(item, selectedSize);

    final addons = <AdditiveModel>[
      ..._mapNestedRestoredAddons(item.additives, transactionId),
      ..._mapFlatRestoredAddons(
        addonsByParentTransaction[transactionId],
        transactionId,
      ),
    ];

    final discount = isReturn
        ? _mapRestoredReturnItemDiscount(item)
        : _mapRestoredNormalItemDiscount(
            item,
            currentSize: currentSize,
            posType: posType,
            useCurrentItemData: useCurrentItemData,
          );

    final orderItem = OrderItem(
      transactionId: transactionId.toString(),
      menuItem: restaurantItem,
      selectedSize: selectedSize,
      quantity: (item.quantity ?? 1).toInt(),
      notes: item.itemNote ?? item.notes,
      addons: addons,
      discount: discount.value,
      isPercentageDiscount: discount.isPercentage,
      isAutoDiscount: discount.isAutoDiscount,
      invoiceDetailsId: item.invoiceDetailsId,
      availableQuantity: item.availableQuantity,
    );

    orderItems.add(orderItem);

    if (useCurrentItemData &&
        _hasRestoredItemChanges(
          item: item,
          currentItem: currentItem,
          currentSize: currentSize,
          appliedDiscount: discount,
          posType: posType,
        )) {
      changedItems.add(
        orderItem.copyWith(menuItem: currentItem!, selectedSize: currentSize),
      );
    }
  }

  return (items: orderItems, changedItems: changedItems);
}

// -----------------------------------------------------------------------------
// Current item lookup
// -----------------------------------------------------------------------------

RestaurantItem? _findCurrentRestaurantItem(
  List<RestaurantItem> restaurantItems,
  int itemId,
) {
  for (final restaurantItem in restaurantItems) {
    if (restaurantItem.itemId == itemId) {
      return restaurantItem;
    }
  }

  return null;
}

ItemSize? _findCurrentItemSize(
  RestaurantItem restaurantItem,
  int? savedSizeId,
) {
  for (final size in restaurantItem.sizes) {
    if (size.sizeId == savedSizeId) {
      return size;
    }
  }

  return null;
}

// -----------------------------------------------------------------------------
// Saved item fallback
// -----------------------------------------------------------------------------

ItemSize? _buildSavedItemSize(RestoredInvoiceItem item) {
  if (item.sizeId == null && item.size == null) {
    return null;
  }

  return ItemSize(
    sizeId: item.sizeId ?? item.size?.id,
    sizeNameAr: item.sizeArabicName ?? item.size?.arabicName,
    sizeNameEn: item.sizeLatinName ?? item.size?.latinName,
    price: item.price ?? item.size?.price,
    isActive: true,
  );
}

RestaurantItem _buildSavedRestaurantItem(
  RestoredInvoiceItem item,
  ItemSize? selectedSize,
) {
  final itemNameAr = item.itemArabicName ?? item.item?.arabicName ?? '';
  final itemNameEn = item.itemLatinName ?? item.item?.latinName ?? '';

  return RestaurantItem(
    itemId: item.itemId ?? item.item?.id ?? 0,
    itemCode: '',
    itemNameAr: itemNameAr,
    itemNameEn: itemNameEn,
    imagePath: item.item?.imagePath ?? item.itemImagePath,
    categoryId: item.item?.categoryId ?? 0,
    defaultPrice: item.price ?? item.item?.price ?? 0.0,
    isOffer: false,
    orderSerial: 0,
    count: 0,
    posTypes: const [],
    sizes: selectedSize != null ? [selectedSize] : const [],
    offersItems: const [],
    isTobaccoTax: item.isTobaccoTax ?? false,
  );
}

// -----------------------------------------------------------------------------
// Normal / Pending item discount
// -----------------------------------------------------------------------------

_RestoredItemDiscount _mapRestoredNormalItemDiscount(
  RestoredInvoiceItem item, {
  required ItemSize? currentSize,
  required int posType,
  required bool useCurrentItemData,
}) {
  final savedDiscount = item.itemDiscount;
  final savedDiscountValue = savedDiscount?.discountValue ?? 0.0;

  // Preserve an existing saved invoice item discount.
  if (savedDiscountValue > 0) {
    return (
      value: savedDiscountValue,
      isPercentage: savedDiscount?.discountNatural == 1,
      isAutoDiscount: false,
    );
  }

  // Detect whether the current POS item has an applicable size discount.
  if (useCurrentItemData && currentSize != null) {
    final sizeDiscount = currentSize.discountForPosType(posType);

    if (sizeDiscount != null && sizeDiscount.discountValue > 0) {
      return (value: 0.0, isPercentage: false, isAutoDiscount: true);
    }
  }

  return (value: 0.0, isPercentage: false, isAutoDiscount: false);
}

// -----------------------------------------------------------------------------
// Return discount - keep existing behavior unchanged
// -----------------------------------------------------------------------------
_RestoredItemDiscount _mapRestoredReturnItemDiscount(RestoredInvoiceItem item) {
  final d = item.itemDiscount;
  return (
    value: d?.discountValue ?? 0.0,
    isPercentage: d?.discountNatural == 1,
    isAutoDiscount: false,
  );
}
// _RestoredItemDiscount _mapRestoredReturnItemDiscount(RestoredInvoiceItem item) {
//   final itemDiscount = item.itemDiscount;
//   final discountValue = itemDiscount?.discountValue ?? 0.0;
//   final isPercentage = itemDiscount?.discountNatural == 1;
//   final invoiceDiscountShare = item.splitedDiscountValue ?? 0.0;

//   // A percentage discount cannot safely be combined with a fixed amount.
//   if (isPercentage) {
//     return (value: discountValue, isPercentage: true, isAutoDiscount: false);
//   }

//   return (
//     value: discountValue + invoiceDiscountShare,
//     isPercentage: false,
//     isAutoDiscount: false,
//   );
// }

// -----------------------------------------------------------------------------
// Detect restored item changes
// -----------------------------------------------------------------------------

bool _hasRestoredItemChanges({
  required RestoredInvoiceItem item,
  required RestaurantItem? currentItem,
  required ItemSize? currentSize,
  required _RestoredItemDiscount appliedDiscount,
  required int posType,
}) {
  if (currentItem == null) return false;

  // Saved unit price from the restored invoice.
  final savedUnitPrice = item.price ?? item.size?.price ?? item.item?.price;

  // Current effective unit price.
  // Use selected size price when available, otherwise default item price.
  final currentUnitPrice = currentSize?.price ?? currentItem.defaultPrice;

  final unitPriceChanged =
      savedUnitPrice != null && !_isSamePrice(savedUnitPrice, currentUnitPrice);

  // Current size discount for selected POS type.
  final sizeDiscount = currentSize?.discountForPosType(posType);

  final hasCurrentSizeDiscount =
      sizeDiscount != null && sizeDiscount.discountValue > 0;

  // Offer items must be recalculated using current item data.
  final isOffer = currentItem.isOffer;

  return unitPriceChanged || hasCurrentSizeDiscount || isOffer;
}

bool _isSamePrice(double first, double second) {
  return (first - second).abs() < 0.000001;
}
