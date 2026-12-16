import 'package:apex_restaurant/featchers/orders/presentation/widgets/tablet_previous_orders.dart';
import 'package:apex_restaurant/featchers/pos/presentation/bloc/pos_bloc.dart';
import 'package:apex_restaurant/featchers/pos/presentation/bloc/pos_event.dart';
import 'package:apex_restaurant/featchers/pos/presentation/pages/pos_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/shared/widgets/retry_state_view.dart';
import '../../../../generated/l10n.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../data/model/get_previous_invoice_request.dart';
import '../../data/model/order_model.dart';
import '../../domain/mapper/restored_invoice_mapper.dart';
import '../bloc/orders_bloc.dart';
import '../bloc/orders_event.dart';
import '../bloc/orders_state.dart';
import '../widgets/held_order_expandable_card.dart';
import '../widgets/orders_segmented_tab.dart';

class OrdersTabletScreen extends StatefulWidget {
  const OrdersTabletScreen({super.key});

  @override
  State<OrdersTabletScreen> createState() => _OrdersTabletScreenState();
}

class _OrdersTabletScreenState extends State<OrdersTabletScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Fetch initial page for previous orders on screen mount
    context.read<OrdersBloc>().add(
      FetchPreviousInvoicesEvent(
        request: GetPreviousInvoiceRequest(
          pageNumber: 1,
          pageSize: kOrdersPageSize,
        ),
      ),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;

    final state = context.read<OrdersBloc>().state;
    // Previous orders use numbered pagination in PreviousOrdersTabletView.
    // Infinite scrolling is reserved for pending/held orders.
    if (state.activeTab == OrderTab.previous) return;

    if (!state.isLoadingMorePinding && state.pindingInvoicesHasMore) {
      context.read<OrdersBloc>().add(LoadMorePindingInvoicesEvent());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onOrdersStateChanged(BuildContext context, OrdersState state) {
    final restored = state.restoredInvoice;
    if (restored == null) return;

    final cartData = restored.toRestoredCartData(context);
    context.read<PosBloc>().add(
      SelectedNavIndexEvent(selectedNavIndex: PosBottomNavEnm.menu),
    );
    context.read<CartBloc>().add(
      SyncRestoredInvoiceEvent(
        cartData,
        canEdit: state.restoredInvoice?.invoice?.canEdit ?? true,
        isPending: state.isPending,
      ),
    );
    context.read<OrdersBloc>().add(ClearRestoredInvoiceEvent());
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final lang = S.of(context);

    return BlocConsumer<OrdersBloc, OrdersState>(
      listenWhen: (prev, curr) =>
          curr.restoredInvoice != null &&
          curr.restoredInvoice != prev.restoredInvoice,
      listener: _onOrdersStateChanged,
      builder: (context, state) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(spacing.md),
            child: Column(
              children: [
                // Top Tab Navigation Bar
                SizedBox(
                  height: 52,
                  child: OrdersSegmentedTab(state: state, l10n: lang),
                ),
                SizedBox(height: spacing.md),

                // Main Content Scrollable View
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      children: [
                        if (state.activeTab == OrderTab.previous) ...[
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return PreviousOrdersTabletView();
                            },
                          ),
                          if (state.errorMessage != null &&
                              state.previousOrders.isNotEmpty &&
                              !state.hasFetchError)
                            RetryStateView(
                              message: state.errorMessage,
                              onRetry: () => context.read<OrdersBloc>().add(
                                const LoadMorePreviousInvoicesEvent(),
                              ),
                            ),
                        ] else ...[
                          _HeldOrdersSummaryCard(
                            count: state.pindingInvoices.length,
                            total: state.pindingInvoices.fold(
                              0.0,
                              (sum, order) => sum + (order.invoiceTotal ?? 0.0),
                            ),
                          ),
                          SizedBox(height: spacing.md),
                          // Responsive Grid View for Pending/Held Orders
                          if (state.status == OrdersStatus.loading &&
                              state.pindingInvoices.isEmpty)
                            const Center(child: CircularProgressIndicator())
                          else if (state.hasFetchError)
                            RetryStateView(
                              message: state.errorMessage,
                              onRetry: () => context.read<OrdersBloc>().add(
                                FetchPindingInvoicesEvent(
                                  request: state.pindingInvoicesFilter,
                                ),
                              ),
                            )
                          else if (state.pindingInvoices.isEmpty &&
                              state.status != OrdersStatus.loading)
                            RetryStateView(
                              isEmpty: true,
                              onRetry: () => context.read<OrdersBloc>().add(
                                FetchPindingInvoicesEvent(
                                  request: state.pindingInvoicesFilter,
                                ),
                              ),
                            )
                          else
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final crossAxisCount = constraints.maxWidth > 900
                                    ? 3
                                    : 2;
                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: crossAxisCount,
                                        crossAxisSpacing: spacing.md,
                                        mainAxisSpacing: spacing.md,
                                        mainAxisExtent: 310,
                                      ),
                                  itemCount: state.pindingInvoices.length,
                                  itemBuilder: (context, index) {
                                    final order = state.pindingInvoices[index];
                                    return HeldOrderExpandableCard(
                                      order: order,
                                      l10n: lang,
                                    );
                                  },
                                );
                              },
                            ),
                          if (state.errorMessage != null &&
                              state.pindingInvoices.isNotEmpty &&
                              !state.hasFetchError)
                            RetryStateView(
                              message: state.errorMessage,
                              onRetry: () => context.read<OrdersBloc>().add(
                                const LoadMorePindingInvoicesEvent(),
                              ),
                            ),
                          if (state.isLoadingMorePinding)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: spacing.md,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeldOrdersSummaryCard extends StatelessWidget {
  const _HeldOrdersSummaryCard({
    required this.count,
    required this.total,
  });

  final int count;
  final double total;

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final colorScheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(spacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
      ),
      child: Row(
        children: [
          Icon(Icons.receipt_long_outlined, color: colorScheme.primary),
          SizedBox(width: spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lang.totalHeldOrders, style: theme.textTheme.bodyMedium),
                Text(lang.ordersCount(count), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Text(
            lang.priceWithCurrency(total.toStringAsFixed(2)),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
