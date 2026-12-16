import 'dart:async';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/helpers/helper_methods.dart';
import '../../../../core/router/routes.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../data/models/category_model.dart';
import '../../data/models/restaurant_item.dart';
import '../bloc/pos_bloc.dart';
import '../bloc/pos_event.dart';
import '../bloc/pos_state.dart';
import '../widgets/cart_floating_summary_bar.dart';
import '../widgets/pos_categories_bar.dart';
import '../widgets/pos_menu_item_card.dart';
import '../widgets/pos_top_app_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../widgets/pos_add_item_handler.dart';
import 'package:apex_restaurant/core/shared/widgets/retry_state_view.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const Duration _searchDebounceDuration = Duration(milliseconds: 400);

  final ScrollController _scrollController = ScrollController();

  Timer? _searchDebounce;

  /// Tracked here (rather than only inside the search field) so the
  /// existing infinite-scroll `LoadMoreItemsEvent` keeps whatever filter is
  /// active instead of silently falling back to the unfiltered list.
  String _currentSearchKey = '';

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nearBottom =
        _scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300;
    if (!nearBottom) return;

    final posState = context.read<PosBloc>().state;
    if (posState.hasMoreItems &&
        !posState.isLoadingMoreItems &&
        posState.status != PosStatus.loading) {
      context.read<PosBloc>().add(const LoadMoreItemsEvent());
    }
  }

  /// Debounced search handler passed down to [PosTopAppBar]. Waits for the

  void _onSearchChanged(String value) {
    final trimmed = value.trim();

    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (!mounted) return;
      if (trimmed == _currentSearchKey) return;

      _currentSearchKey = trimmed;

      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }

      context.read<PosBloc>().add(
        SearchItemsEvent(
          searchKey: trimmed,
          deliveryCompanyId: context.read<CartBloc>().state.menuCompanyId,
        ),
      );
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return Scaffold(
      appBar: PosTopAppBar(onSearchChanged: _onSearchChanged),
      bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
        builder: (context, cartState) {
          if (cartState.items.isEmpty) return const SizedBox.shrink();

          final totalItems = cartState.items.fold<int>(
            0,
            (sum, item) => sum + item.quantity,
          );

          return CartFloatingSummaryBar(
            itemCount: totalItems,
            totalAmount: cartState.grandTotal,
            onViewCartPressed: () => context.pushNamed(Routes.cartScreen),
          );
        },
      ),
      body: PosMenuCompanySync(
        child: BlocConsumer<PosBloc, PosState>(
          listener: (context, state) {
            if (state.toastMessage != null) {
              HelperMethods.showSnackBar(
                context: context,
                message: state.toastMessage!,
                isError: false,
              );

              context.read<PosBloc>().add(const DismissToastEvent());
            }
          },
          builder: (context, state) {
            final cartState = context.watch<CartBloc>().state;
            return Column(
              children: [
                Divider(),
                if (state.fetchError == PosFetchError.settings ||
                    state.fetchError == PosFetchError.foodAdditives)
                  RetryStateView(
                    message: state.errorMessage,
                    onRetry: () {
                      final bloc = context.read<PosBloc>();
                      if (state.fetchError == PosFetchError.settings) {
                        bloc.add(LoadSettingsEvent());
                      } else {
                        bloc.add(const LoadFoodAdditivesEvent());
                      }
                    },
                  ),
                PosCategoriesBar(
                  categories: state.categories,
                  selectedCategoryId: state.selectedCategory?.id,
                  onCategorySelected: (cat) {
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(0);
                    }
                    context.read<PosBloc>().add(
                      SelectCategoryEvent(
                        category: cat,
                        deliveryCompanyId: cartState.menuCompanyId,
                      ),
                    );
                  },
                ),
                SizedBox(height: spacing.sm),
                Divider(),
                SizedBox(height: spacing.sm),

                Expanded(
                  child:
                      state.status == PosStatus.loading &&
                          state.currentMenuItems.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : (state.fetchError == PosFetchError.menuItems ||
                            state.fetchError == PosFetchError.categories) &&
                            state.currentMenuItems.isEmpty
                      ? RetryStateView(
                          message: state.errorMessage,
                          onRetry: () {
                            final bloc = context.read<PosBloc>();
                            bloc.add(const LoadCategoriesEvent());
                            bloc.add(LoadItemsEvent(state.currentItemsRequest));
                          },
                        )
                      : _buildItemsGrid(
                          context,
                          state.selectedCategory?.id,
                          state.currentMenuItems,
                          state.selectedCategory?.additives ?? [],
                          cartState,
                          state.isLoadingMoreItems,
                          errorMessage: state.fetchError == PosFetchError.menuItems
                              ? state.errorMessage
                              : null,
                          onRetry: () => context.read<PosBloc>().add(
                            LoadItemsEvent(
                              state.currentItemsRequest,
                              loadMore: state.currentMenuItems.isNotEmpty,
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildItemsGrid(
    BuildContext parentContext,
    dynamic categoryId,
    List<RestaurantItem> items,
    List<AdditiveModel> additives,
    CartState cartState,
    bool isLoadingMore, {
    String? errorMessage,
    required VoidCallback onRetry,
  }) {
    final spacing = context.spacing;

    if (items.isEmpty) {
      return RetryStateView(
        isEmpty: errorMessage == null,
        message: errorMessage,
        onRetry: onRetry,
      );
    }

    return CustomScrollView(
      key: ValueKey(categoryId),
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.md,
            vertical: spacing.xs,
          ),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: spacing.sm,
              mainAxisSpacing: spacing.sm,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              // final item = items[index];
              // final matchedCategory = context
              //     .read<PosBloc>()
              //     .state
              //     .categories
              //     .where((cat) => cat.id == item.categoryId);
              // final List<AdditiveModel> itemCatAdditives =
              //     matchedCategory.isNotEmpty
              //     ? matchedCategory.first.additives ?? []
              //     : [];

              final item = items[index];
              return PosMenuItemCard(
                item: item,
                onAddPressed: () =>
                    PosAddItemHandler.onAddPressed(parentContext, item),
              );
            }, childCount: items.length),
          ),
        ),
        if (errorMessage != null)
          SliverToBoxAdapter(
            child: RetryStateView(
              message: errorMessage,
              onRetry: onRetry,
            ),
          )
        else if (isLoadingMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.md),
              child: const Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }

  // void _onAddPressed(
  //   BuildContext parentContext,
  //   RestaurantItem item,
  //   List<AdditiveModel> additives,
  //   CartState cartState,
  // ) {
  //   if (cartState.selectedPerson == null) {
  //     HelperMethods.openPicker(parentContext, cartState.persons);
  //     return;
  //   }

  //   context.read<CartBloc>().add(
  //     OpenNewCartEvent(
  //       openNewCartRequest: OpenNewCartRequest(
  //         empId: 1,
  //         companyName: "",
  //         priceIncludeVAT: cartState.priceIncludeVat,
  //         applyVAT: cartState.settingsModel?.vat?.vatActive ?? false,
  //         vatRatio: 15,
  //         applyTobaccoTax: true,
  //         systemApplyDiscount: true,
  //         userCanAddDiscount: true,
  //         decimalCount: 2,
  //       ),
  //     ),
  //   );

  //   // final needsCustomization = item.sizes.length > 1 || additives.isNotEmpty;

  //   // if (!needsCustomization) {
  //   //   final orderItem = OrderItem(
  //   //     transactionId: TransactionIdGenerator.nextId.toString(),
  //   //     menuItem: item,
  //   //     selectedSize: item.sizes.isNotEmpty ? item.sizes.first : null,
  //   //     quantity: 1,
  //   //     discount:
  //   //         item.sizes.first.discounts?.first?.discount?.discountValue ?? 0,
  //   //     isPercentageDiscount:
  //   //         item.sizes.first.discounts?.first?.discount?.discountNatural == 1,
  //   //   );
  //   //   parentContext.read<CartBloc>().add(AddOrderItemToCartEvent(orderItem));
  //   //   return;
  //   // }

  //   final posBloc = parentContext.read<PosBloc>();

  //   ItemCustomizationSheet.show(parentContext, item, posBloc, (
  //     customItem,
  //     returnedAdditives, {
  //     required selectedSize,
  //     required selectedAddons,
  //     required discount,
  //     required isPercentageDiscount,
  //     required notes,
  //     required quantity,
  //   }) {
  //     final orderItem = OrderItem(
  //       transactionId: TransactionIdGenerator.nextId.toString(),
  //       menuItem: customItem,
  //       selectedSize: selectedSize,
  //       addons: selectedAddons,
  //       quantity: quantity,
  //       notes: notes,
  //       discount: discount,
  //       isPercentageDiscount: isPercentageDiscount,
  //     );

  //     parentContext.read<CartBloc>().add(AddOrderItemToCartEvent(orderItem));
  //   });
  // }
}
