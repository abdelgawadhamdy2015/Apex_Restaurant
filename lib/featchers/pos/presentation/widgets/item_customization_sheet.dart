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
import 'add_to_cart_bar.dart';
import 'discount_type_toggle.dart';
import 'item_addon_tile.dart';
import 'item_customization_header.dart';
import 'item_size_selector.dart';

class ItemCustomizationSheet extends StatefulWidget {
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

  /// True when editing an item of a return invoice.
  final bool isReturnInvoice;

  /// Original returnable amount of the item.
  final int returnLimit;

  /// Original returnable amount per addon, keyed by addon arabicName.
  final Map<String, int> addonReturnLimits;

  const ItemCustomizationSheet({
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: ItemCustomizationSheet(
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
    );
  }

  @override
  State<ItemCustomizationSheet> createState() => _ItemCustomizationSheetState();
}

class _ItemCustomizationSheetState extends State<ItemCustomizationSheet>
    with ItemDiscountHandler<ItemCustomizationSheet> {
  @override
  RestaurantItem get item => widget.item;

  bool get _isReturn => widget.isReturnInvoice && widget.existingItem != null;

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

    // Apply the initial size discount after the first frame.
    // Return invoices keep their original discount behavior.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isReturn) return;

      setState(() {
        syncDiscountFieldsWithSize(context);
      });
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

    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(spacing.radiusPill),
          ),
        ),
        height: MediaQuery.of(context).size.height * 0.9,
        child: BlocListener<CartBloc, CartState>(
          listenWhen: (previous, current) {
            return !_isReturn &&
                previous.selectedOrderType != current.selectedOrderType;
          },
          listener: (context, state) {
            if (!mounted || _isReturn) return;

            setState(() {
              syncDiscountFieldsWithSize(context);
            });
          },
          child: BlocBuilder<PosBloc, PosState>(
            bloc: widget.posBloc,
            builder: (context, posState) {
              final isLoadingAddons =
                  posState.categories.isEmpty &&
                  posState.status == PosStatus.loading;

              final List<AdditiveModel> additives = additivesFor(posState);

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

              final isDiscountEnabled = calculateIsDiscountEnabled(context);

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  ItemCustomizationHeader(
                    itemNameAr: widget.item.itemNameAr,
                    imagePath: widget.item.imagePath,
                  ),
                  const Divider(height: 1),

                  // Customization content
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(spacing.md),
                      children: [
                        // Size selector
                        Text(
                          lang.productSize,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: spacing.sm),
                        ItemSizeSelector(
                          sizes: widget.item.sizes,
                          selectedIndex: selectedSizeIndex,
                          onSelected: (index) {
                            setState(() {
                              selectedSizeIndex = index;

                              if (!_isReturn) {
                                syncDiscountFieldsWithSize(context);
                              }
                            });
                          },
                        ),
                        SizedBox(height: spacing.xl),

                        // Addons
                        Text(
                          lang.addons,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: spacing.xs),
                        if (isLoadingAddons)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: spacing.lg),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (additives.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: spacing.sm),
                            child: Text(
                              'لا توجد إضافات متاحة',
                              style: textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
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
                        SizedBox(height: spacing.sm),

                        // Special notes
                        Text(
                          lang.specialNotes,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: spacing.sm),
                        TextField(
                          controller: notesController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: lang.specialNotesHint,
                            fillColor:
                                theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                        SizedBox(height: spacing.xl),

                        // Item discount
                        Text(
                          lang.specialDiscount,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: spacing.sm),
                        DiscountTypeToggle(
                          enabled: isDiscountEnabled,
                          isPercentage: isPercentageDiscount,
                          onChanged: (value) {
                            setState(() {
                              isPercentageDiscount = value;
                            });
                          },
                        ),
                        SizedBox(height: spacing.sm),
                        TextField(
                          enabled: isDiscountEnabled,
                          controller: discountController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: lang.enterDiscountValue,
                            fillColor: theme.colorScheme.onSurface,
                            border: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        SizedBox(height: spacing.xl),
                      ],
                    ),
                  ),

                  // Add to cart bar
                  AddToCartBar(
                    quantity: quantity,
                    onIncrement: () {
                      if (_canIncreaseQuantity) {
                        setState(() => quantity++);
                      }
                    },
                    onDecrement: () {
                      if (_canDecreaseQuantity) {
                        setState(() => quantity--);
                      }
                    },
                    totalPrice: previewTotal(additives),
                    onConfirm: () {
                      if (_isLockedReturn) return;
                      _handleConfirm(context, additives, lang);
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // Confirm item and validate input.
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

    // Automatic size discounts are resolved by the cart using the selected
    // size and current POS type. Do not save them as manual item discounts.
    final discountValue = _isReturn
        ? (double.tryParse(discountController.text) ?? 0.0)
        : (isAutoDiscount
              ? 0.0
              : (double.tryParse(discountController.text) ?? 0.0));

    final discountIsPercentage = _isReturn
        ? isPercentageDiscount
        : (isAutoDiscount ? true : isPercentageDiscount);

    final selectedAddons = getSelectedAddonsList(
      additives,
      existing: widget.existingItem,
      isReturn: _isReturn,
    );

    Navigator.pop(context);

    widget.onConfirm(
      widget.item,
      additives,
      selectedSize: selectedSize,
      selectedAddons: selectedAddons,
      discount: discountValue,
      isPercentageDiscount: discountIsPercentage,
      notes: notesController.text,
      quantity: quantity,
    );
  }
}
