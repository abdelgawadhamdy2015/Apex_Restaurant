import 'package:apex_restaurant/core/helpers/size_helper.dart';
import 'package:apex_restaurant/featchers/cart/data/enums/cart_enum.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_state.dart';
import 'package:apex_restaurant/featchers/pos/domain/entities/get_items_request_model.dart';
import 'package:apex_restaurant/featchers/pos/presentation/tablet_widgets/tablet_item_customization.dart';

import '../../../../../core/helpers/extensions.dart';
import '../../bloc/cart_bloc.dart';
import '../../bloc/cart_event.dart';
import '../../../../pos/domain/entities/order_item.dart';
import '../../../../pos/presentation/bloc/pos_bloc.dart';
import '../../../../pos/presentation/widgets/item_customization_sheet.dart';
import '../../../../../generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A single order item row: image, name, price, size/addons/notes and
/// quantity controls. Tapping the tile opens the customization sheet.
class CartItemTile extends StatelessWidget {
  const CartItemTile({super.key, required this.index, required this.item});

  final int index;
  final OrderItem item;

  static final Map<int, DateTime> _lastTapTimes = {};

  bool _canOpen(int index) {
    final now = DateTime.now();
    final lastTap = _lastTapTimes[index];

    if (lastTap != null &&
        now.difference(lastTap) < const Duration(milliseconds: 500)) {
      return false;
    }

    _lastTapTimes[index] = now;
    return true;
  }

  List<String> _formattedAddons({required bool isReturn}) {
    final addonCounts = <String, int>{};

    for (final addon in item.addons) {
      if (isReturn) {
        // Return invoice: show the addon's availableQuantity.
        addonCounts.putIfAbsent(
          addon.arabicName,
          () => (addon.availableQuantity ?? 0).toInt(),
        );
      } else {
        addonCounts[addon.arabicName] =
            (addonCounts[addon.arabicName] ?? 0) + 1;
      }
    }

    return addonCounts.entries
        .map((entry) => '+ ${entry.key} ${entry.value}x')
        .toList();
  }

  Future<void> _openEditSheet(BuildContext context) async {
    // Prevent double tap.
    if (!_canOpen(index)) return;

    final posBloc = context.read<PosBloc>();
    final cartBloc = context.read<CartBloc>();

    final fetchedItem = await posBloc.fetchItemDetails(
      request: GetItemsRequest(
        categoryId: item.menuItem.categoryId,
        itemIds: [item.menuItem.itemId],
        companyId:
            cartBloc.state.selectedOrderType == CartOrderType.DELIVERY_COMPANY
            ? cartBloc.state.selectedDeliveryCompany?.id
            : null,
      ),
    );

    final restaurantItem =
        fetchedItem ??
        posBloc.state.currentMenuItems.firstWhere(
          (m) => m.itemId == item.menuItem.itemId,
          orElse: () => item.menuItem,
        );

    if (!context.mounted) return;

    final isReturn = cartBloc.state.isReturnInvoice == true;
    final addonLimits = isReturn
        ? {
            for (final a in item.addons)
              a.arabicName: cartBloc.returnAddonLimitFor(a),
          }
        : <String, int>{};

    void onConfirm(
      restaurantItem,
      additives, {
      required selectedSize,
      required selectedAddons,
      required discount,
      required isPercentageDiscount,
      required String notes,
      required int quantity,
    }) {
      cartBloc.add(
        EditCartItemEvent(
          index: index,
          selectedSize: selectedSize,
          selectedAddons: selectedAddons,
          discount: discount,

          isPercentageDiscount: isPercentageDiscount,
          notes: notes,
          quantity: quantity,
        ),
      );
    }

    if (SizeHelper.isMobile) {
      ItemCustomizationSheet.show(
        context,
        restaurantItem,
        posBloc,
        onConfirm,
        existingItem: item,
        cartIndex: index,
        isReturnInvoice: isReturn,
        returnLimit: cartBloc.returnLimitFor(item),
        addonReturnLimits: addonLimits,
      );
    } else {
      TabletItemCustomizationDialog.show(
        context,
        restaurantItem,
        posBloc,
        onConfirm,
        existingItem: item,
        cartIndex: index,
        isReturnInvoice: isReturn,
        returnLimit: cartBloc.returnLimitFor(item),
        addonReturnLimits: addonLimits,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final icons = context.iconSizes;
    final lang = S.of(context);

    // watch (not read) so the price refreshes when the server result arrives.
    final cartState = context.watch<CartBloc>().state;
    final isReturnInvoice = cartState.isReturnInvoice == true;

    final sizeName = item.selectedSize?.sizeNameAr ?? '';
    final formattedAddons = _formattedAddons(isReturn: isReturnInvoice);
    final hasNotes = item.notes != null && item.notes!.isNotEmpty;

    // ---- Prices: same source as the summary (calculation server) ----
    final lineGross = cartState.lineGrossFor(item); // before discount
    final lineDiscount = cartState.lineDiscountFor(item, index);
    final lineTotal = cartState.lineTotalFor(item, index); // after discount
    final hasDiscount = lineDiscount > 0.0001;

    // Return invoice: show/edit availableQuantity. Normal: quantity.
    final int displayedQuantity = isReturnInvoice
        ? (item.availableQuantity ?? 0).toInt()
        : item.quantity;

    // Original returnable amount (only meaningful for return invoices).
    final int returnLimit = isReturnInvoice
        ? context.read<CartBloc>().returnLimitFor(item)
        : 0;

    // Return invoice with nothing available: lock both buttons.
    final bool isLockedReturn = isReturnInvoice && returnLimit <= 0;

    final bool canIncreaseQuantity =
        cartState.canEdit &&
        !isLockedReturn &&
        (!isReturnInvoice || displayedQuantity < returnLimit);

    final bool canDecreaseQuantity =
        cartState.canEdit &&
        !isLockedReturn &&
        (!isReturnInvoice || displayedQuantity > 1);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.md,
        vertical: spacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface,

        border: cartState.itemsHasError?.contains(item.menuItem.itemId) == true
            ? Border.all(color: theme.colorScheme.onError)
            : null,
      ),
      child: InkWell(
        onTap: !isLockedReturn ? () => _openEditSheet(context) : null,
        borderRadius: BorderRadius.circular(spacing.radiusLg),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(spacing.radiusLg),
                    child: Container(
                      width: 80,
                      height: 80,
                      color: theme.colorScheme.onPrimary,
                      child: item.menuItem.imagePath != null
                          ? Image.network(
                              item.menuItem.imagePath!,
                              fit: BoxFit.cover,
                            )
                          : Icon(
                              Icons.fastfood,
                              color: theme.colorScheme.onSurfaceVariant,
                              size: icons.lg,
                            ),
                    ),
                  ),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.menuItem.itemNameAr,
                                textAlign: TextAlign.right,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onPrimary,
                                ),
                              ),
                            ),
                            SizedBox(width: spacing.xs),
                            Text.rich(
                              softWrap: true,
                              TextSpan(
                                children: [
                                  // Old price (before discount), struck through.
                                  if (hasDiscount)
                                    TextSpan(
                                      text: '${lineGross.toStringAsFixed(2)} ',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            decoration:
                                                TextDecoration.lineThrough,
                                            decorationColor: theme
                                                .colorScheme
                                                .onPrimary
                                                .withValues(alpha: .5),
                                            color: theme.colorScheme.onPrimary
                                                .withValues(alpha: .5),
                                            fontWeight: FontWeight.normal,
                                          ),
                                    ),
                                  // Final price (after discount).
                                  TextSpan(
                                    text:
                                        '${lineTotal.toStringAsFixed(2)} ${lang.currencySarShort}',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.primary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (sizeName.isNotEmpty) ...[
                          SizedBox(height: spacing.xxs),
                          Text(
                            lang.sizeWithVal(sizeName),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSecondary,
                            ),
                          ),
                        ],
                        if (cartState.viewOfferIngredientsInInvoice &&
                            item.menuItem.isOffer) ...[
                          SizedBox(height: spacing.xxs),
                          ...item.menuItem.offersItems.map(
                            (offer) => Padding(
                              padding: EdgeInsets.only(top: spacing.xxs / 2),
                              child: Text(
                                offer.ingrediantNameAr,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (formattedAddons.isNotEmpty) ...[
                          SizedBox(height: spacing.xxs),
                          ...formattedAddons.map(
                            (addonText) => Padding(
                              padding: EdgeInsets.only(top: spacing.xxs / 2),
                              child: Text(
                                addonText,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.secondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (hasNotes) ...[
                          SizedBox(height: spacing.xxs),
                          Text(
                            item.notes!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onPrimary.withValues(
                                alpha: .5,
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: spacing.sm),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: theme.colorScheme.error,
                                size: icons.md,
                              ),
                              onPressed: cartState.canRemoveInvoice
                                  ? () => context.read<CartBloc>().add(
                                      RemoveItemEvent(index),
                                    )
                                  : null,
                            ),
                            const Spacer(),
                            Container(
                              height: 38,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(
                                  spacing.radiusMd,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 18),
                                    color: theme.colorScheme.onSecondary,
                                    onPressed: canIncreaseQuantity
                                        ? () => context.read<CartBloc>().add(
                                            UpdateItemQuantityEvent(index, 1),
                                          )
                                        : null,
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: spacing.xs,
                                    ),
                                    child: Text(
                                      '$displayedQuantity',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 18),
                                    color: theme.colorScheme.onSecondary,
                                    onPressed: canDecreaseQuantity
                                        ? () => context.read<CartBloc>().add(
                                            UpdateItemQuantityEvent(index, -1),
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: spacing.md),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              thickness: 0.8,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}
