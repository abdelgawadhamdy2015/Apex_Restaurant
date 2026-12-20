import 'package:apex_restaurant/core/themes/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/helpers/helper_methods.dart';
import '../../../../core/helpers/item_discount_handler.dart';
import '../../../../generated/l10n.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../data/models/category_model.dart';
import '../../data/models/restaurant_item.dart';
import '../../domain/entities/order_item.dart';
import '../bloc/pos_bloc.dart';
import '../bloc/pos_state.dart';
import '../widgets/discount_type_toggle.dart';
import '../widgets/item_addon_tile.dart';
import '../widgets/item_size_selector.dart';

class TabletItemCustomizationDialog extends StatefulWidget {
  final RestaurantItem item;
  final PosBloc posBloc;
  final Function(
    RestaurantItem item,
    List<AdditiveModel> additives, {
    required ItemSize selectedSize,
    required List<AdditiveModel> selectedAddons,
    required double discount,
    required bool isPercentageDiscount,
    required String notes,
    required int quantity,
  })
  onConfirm;

  final OrderItem? existingItem;
  final int? cartIndex;

  /// True when editing an item of a return invoice. In that case the stepper
  /// edits availableQuantity (1..[returnLimit]) and addons can't exceed the
  /// counts they had when the dialog opened.
  final bool isReturnInvoice;

  /// Original returnable amount of the item (only used for return invoices).
  final int returnLimit;

  /// Original returnable amount per addon, keyed by addon arabicName.
  final Map<String, int> addonReturnLimits;

  const TabletItemCustomizationDialog({
    super.key,
    required this.item,
    required this.posBloc,
    required this.onConfirm,
    this.existingItem,
    this.cartIndex,
    this.isReturnInvoice = false,
    this.returnLimit = 0,
    this.addonReturnLimits = const {},
  });

  static void show(
    BuildContext context,
    RestaurantItem item,
    PosBloc posBloc,
    Function(
      RestaurantItem item,
      List<AdditiveModel> additives, {
      required dynamic selectedSize,
      required List<AdditiveModel> selectedAddons,
      required double discount,
      required bool isPercentageDiscount,
      required String notes,
      required int quantity,
    })
    onConfirm, {
    OrderItem? existingItem,
    int? cartIndex,
    bool isReturnInvoice = false,
    int returnLimit = 0,
    Map<String, int> addonReturnLimits = const {},
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 40,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: SizedBox(
              width: double.infinity,
              height: MediaQuery.sizeOf(context).height * 0.85,
              child: TabletItemCustomizationDialog(
                item: item,
                posBloc: posBloc,
                onConfirm: onConfirm,
                existingItem: existingItem,
                cartIndex: cartIndex,
                isReturnInvoice: isReturnInvoice,
                returnLimit: returnLimit,
                addonReturnLimits: addonReturnLimits,
              ),
            ),
          ),
        ),
    );
  }

  @override
  State<TabletItemCustomizationDialog> createState() =>
      _TabletItemCustomizationDialogState();
}

class _TabletItemCustomizationDialogState
    extends State<TabletItemCustomizationDialog>
    with ItemDiscountHandler<TabletItemCustomizationDialog> {
  @override
  RestaurantItem get item => widget.item;
  bool get _isEditMode => widget.existingItem != null;

  bool get _isReturn => widget.isReturnInvoice && _isEditMode;

  /// Return invoice with nothing available: nothing can be changed.
  bool get _isLockedReturn => _isReturn && widget.returnLimit <= 0;

  @override
  void initState() {
    super.initState();
    prefillFromExistingItem(widget.existingItem);

    // Return invoice: the editable amount is availableQuantity, not quantity.
    if (_isReturn && widget.returnLimit > 0) {
      final available = (widget.existingItem?.availableQuantity ?? 0).toInt();
      quantity = available.clamp(1, widget.returnLimit).toInt();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isReturn) return;
      setState(() => syncDiscountFieldsWithSize(context));
    });
  }

  bool get _canIncreaseQuantity =>
      !_isLockedReturn && (!_isReturn || quantity < widget.returnLimit);

  bool get _canDecreaseQuantity => !_isLockedReturn && quantity > 1;

  bool _canIncreaseAddon(
    int index,
    int currentQty,
    List<AdditiveModel> additives,
  ) {
    if (_isLockedReturn) return false;
    if (!_isReturn) return true;
    final limit = widget.addonReturnLimits[additives[index].arabicName] ?? 0;
    return currentQty < limit;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final spacing = context.spacing;
    final lang = S.of(context);
    final isDiscountEnabled = calculateIsDiscountEnabled(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: BlocListener<CartBloc, CartState>(
        listenWhen: (previous, current) =>
            !_isReturn &&
            previous.selectedOrderType != current.selectedOrderType,
        listener: (context, state) {
          if (!mounted || _isReturn) return;
          setState(() => syncDiscountFieldsWithSize(context));
        },
        child: BlocBuilder<PosBloc, PosState>(
          bloc: widget.posBloc,
          builder: (context, posState) {
            final isLoadingAddons =
                posState.categories.isEmpty &&
                posState.status == PosStatus.loading;
            final additives = additivesFor(posState);
            prefillAddonsOnce(
              additives,
              widget.existingItem,
              isReturn: _isReturn,
            );
            syncPreview(
              additives,
              existing: widget.existingItem,
              isReturn: _isReturn,
            );
            return Column(
              children: [
                _buildHeader(theme, textTheme, lang),
                const Divider(height: 1),
                Expanded(
                  child: Row(
                    children: [
                      // Column 1: Sizes & Addons
                      Expanded(
                        flex: 5,
                        child: ListView(
                          padding: EdgeInsets.all(spacing.lg),
                          children: [
                            Text(
                              lang.productSize,
                              style: textTheme.titleMedium,
                            ),
                            SizedBox(height: spacing.sm),
                            ItemSizeSelector(
                              sizes: widget.item.sizes,
                              selectedIndex: selectedSizeIndex,
                              onSelected: (idx) {
                                setState(() {
                                  selectedSizeIndex = idx;
                                  syncDiscountFieldsWithSize(context);
                                });
                              },
                            ),
                            SizedBox(height: spacing.lg),
                            Text(lang.addons, style: textTheme.titleMedium),
                            SizedBox(height: spacing.sm),
                            if (isLoadingAddons)
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: spacing.lg,
                                ),
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (additives.isEmpty)
                              Text(
                                lang.noAddonsAvailable,
                                style: textTheme.bodyMedium,
                              )
                            else
                              ...List.generate(additives.length, (index) {
                                final addon = additives[index];
                                final currentQty = addonQuantities[index] ?? 0;

                                return ItemAddonTile(
                                  addon: addon,
                                  quantity: currentQty,
                                  onDecrement: () {
                                    if (_isLockedReturn) return;
                                    setState(() {
                                      if (currentQty > 1) {
                                        addonQuantities[index] = currentQty - 1;
                                      } else {
                                        addonQuantities.remove(index);
                                      }
                                    });
                                  },
                                  onIncrement: () {
                                    // Return invoice: never above original count.
                                    if (!_canIncreaseAddon(
                                      index,
                                      currentQty,
                                      additives,
                                    )) {
                                      return;
                                    }
                                    setState(() {
                                      addonQuantities[index] = currentQty + 1;
                                    });
                                  },
                                );
                              }),
                          ],
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        color: theme.dividerColor.withValues(alpha: 0.1),
                      ),

                      // Column 2: Controls & Actions
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: EdgeInsets.all(spacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.specialNotes,
                                style: textTheme.titleMedium,
                              ),
                              TextField(
                                controller: notesController,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText: lang.specialNotes,
                                ),
                              ),
                              SizedBox(height: spacing.lg),
                              Text(
                                lang.specialDiscount,
                                style: textTheme.titleMedium,
                              ),
                              DiscountTypeToggle(
                                enabled: isDiscountEnabled,
                                isPercentage: isPercentageDiscount,
                                onChanged: (val) =>
                                    setState(() => isPercentageDiscount = val),
                              ),
                              TextField(
                                enabled: isDiscountEnabled,
                                controller: discountController,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  hintText: lang.specialDiscount,
                                ),
                              ),
                              const Spacer(),

                              // Stepper
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      Icons.remove,
                                      color: theme.colorScheme.onSecondary,
                                    ),
                                    onPressed: _canDecreaseQuantity
                                        ? () => setState(() => quantity--)
                                        : null,
                                  ),
                                  Text(
                                    '$quantity',
                                    style: textTheme.titleMedium,
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.add,
                                      color: theme.colorScheme.onSecondary,
                                    ),
                                    onPressed: _canIncreaseQuantity
                                        ? () => setState(() => quantity++)
                                        : null,
                                  ),
                                ],
                              ),
                              SizedBox(height: spacing.md),

                              // Submit Button
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: AppColors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _isLockedReturn
                                    ? null
                                    : () => _handleConfirm(
                                        context,
                                        additives,
                                        lang,
                                      ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _isEditMode
                                          ? lang.edit
                                          : lang.addToCartWithPrice(
                                              previewTotal(
                                                additives,
                                              ).toStringAsFixed(2),
                                            ),
                                    ),
                                    if (_isEditMode)
                                      Text(
                                        '${previewTotal(additives).toStringAsFixed(2)} ${lang.currencySarShort}',
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _handleConfirm(
    BuildContext context,
    List<AdditiveModel> additives,
    S lang,
  ) {
    if (widget.item.sizes.isEmpty) {
      HelperMethods.showSnackBar(
        context: context,
        message: lang.thisItemHasNoValidSize,
        isError: true,
      );
      return;
    }

    final selectedSize = widget.item.sizes[selectedSizeIndex];
    if (widget.item.sizes.length > 1 && (selectedSize.sizeId ?? 0) <= 0) {
      HelperMethods.showSnackBar(
        context: context,
        message: lang.pleaseSelectValidSize,
        isError: true,
      );
      return;
    }

    Navigator.pop(context);
    widget.onConfirm(
      widget.item,
      additives,
      selectedSize: selectedSize,
      selectedAddons: getSelectedAddonsList(
        additives,
        existing: widget.existingItem,
        isReturn: _isReturn,
      ),
      discount: _isReturn
          ? (double.tryParse(discountController.text) ?? 0.0)
          : (isAutoDiscount
                ? 0.0
                : (double.tryParse(discountController.text) ?? 0.0)),
      isPercentageDiscount: _isReturn
          ? isPercentageDiscount
          : (isAutoDiscount ? true : isPercentageDiscount),
      notes: notesController.text,
      quantity: quantity,
    );
  }

  Widget _buildHeader(ThemeData theme, TextTheme textTheme, S lang) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: theme.colorScheme.surface,
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.close, color: theme.colorScheme.onSecondary),
            onPressed: () => Navigator.pop(context),
          ),
          if (_isEditMode) ...[
            const SizedBox(width: 8),
            Chip(
              avatar: const Icon(Icons.edit, size: 16),
              label: Text(lang.edit),
              backgroundColor: theme.colorScheme.primaryContainer,
            ),
          ],
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.item.itemNameAr,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child:
                widget.item.imagePath != null &&
                    widget.item.imagePath!.isNotEmpty
                ? Image.network(
                    widget.item.imagePath!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _buildPlaceholderImage(theme),
                  )
                : _buildPlaceholderImage(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage(ThemeData theme) {
    return Container(
      width: 48,
      height: 48,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(Icons.fastfood, color: theme.colorScheme.onSurfaceVariant),
    );
  }
}
