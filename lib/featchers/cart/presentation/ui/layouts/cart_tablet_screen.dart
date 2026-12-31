import '../../../../../core/helpers/extensions.dart';
import '../../../../../core/shared/widgets/retry_state_view.dart';
import '../../../../../core/helpers/helper_methods.dart';
import '../../../../../core/helpers/restaurant_constants.dart';
import '../../../data/enums/cart_enum.dart';
import '../../../data/models/get_client_request.dart';
import '../../bloc/cart_bloc.dart';
import '../../bloc/cart_event.dart';
import '../../bloc/cart_state.dart';
import '../widgets/address_card.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/cart_top_bar.dart';
import '../widgets/customer_info_card.dart';
import '../widgets/delivery_agent_selector.dart';
import '../widgets/delivery_company_selector.dart';
import '../widgets/dine_in_selector.dart';
import '../widgets/discount_section.dart';
import '../widgets/header_info_card.dart';
import '../widgets/order_summary_card.dart';
import '../widgets/order_type_selector.dart';
import '../widgets/takeaway_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../generated/l10n.dart';

class TabletCartPanel extends StatelessWidget {
  const TabletCartPanel({super.key, this.onPartialReturnSuccess});

  final VoidCallback? onPartialReturnSuccess;

  void _onCartStateChanged(BuildContext context, CartState state) {
    if (state.errorMessage != null) {
      HelperMethods.showSnackBar(
        context: context,
        message: state.errorMessage ?? S.of(context).somethingWentWrong,
        isError: true,
      );
    }
    if (state.successMessage != null) {
      HelperMethods.showSnackBar(
        context: context,
        message: state.successMessage ?? S.of(context).savedSuccessfully,
        isError: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canInteractWithCart = context.select(
      (CartBloc bloc) => bloc.state.canEdit || bloc.state.isReturn,
    );
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        children: [
          IgnorePointer(
            ignoring: !canInteractWithCart,
            child: CartTopBar(
              onClearAll: () => context.read<CartBloc>().add(ClearCartEvent()),
            ),
          ),
          Expanded(
            child: BlocConsumer<CartBloc, CartState>(
              listenWhen: (previous, current) =>
                  previous.errorMessage != current.errorMessage ||
                  previous.successMessage != current.successMessage,
              listener: _onCartStateChanged,
              builder: (context, state) {
                final lang = S.of(context);
                return Column(
                  children: [
                    if (state.cartDataErrorMessage != null)
                      RetryStateView(
                        message: state.cartDataErrorMessage,
                        onRetry: () =>
                            context.read<CartBloc>().add(LoadCartDataEvent()),
                      ),
                    if (state.personsErrorMessage != null &&
                        state.persons.isEmpty)
                      RetryStateView(
                        message: state.personsErrorMessage,
                        onRetry: () => context.read<CartBloc>().add(
                          LoadPersonsData(
                            request: GetClientsRequest(isSupplier: false),
                          ),
                        ),
                      ),
                    Expanded(
                      child: state.status == CartStatus.loading
                          ? const Center(child: CircularProgressIndicator())
                          : Expanded(
                              child: state.status == CartStatus.loading
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : _PosTabletCartContent(
                                      state: state,
                                      onPartialReturnSuccess:
                                          onPartialReturnSuccess,
                                    ),
                            ),
                    ),
                    if (!state.canEdit || state.isReturn)
                      Padding(
                        padding: EdgeInsets.all(context.spacing.sm),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                context.read<CartBloc>().add(ClearCartEvent()),
                            icon: const Icon(Icons.add_shopping_cart),
                            label: Text(lang.btnNewOrder),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PosTabletCartContent extends StatelessWidget {
  const _PosTabletCartContent({
    required this.state,
    this.onPartialReturnSuccess,
  });

  final CartState state;
  final VoidCallback? onPartialReturnSuccess;

  Widget _orderTypeSpecificSection(CartState state) {
    switch (state.selectedOrderType) {
      case CartOrderType.TAKEAWAY:
        return const SizedBox.shrink();
      case CartOrderType.DELIVERY:
        return DeliveryAgentSelector(deliveryMens: state.deliveryAgents);
      case CartOrderType.DINE_IN:
        return DineInSelector(persons: state.persons, waiters: state.waiters);
      case CartOrderType.FROMBRANCH:
        return TakeawaySection(
          controller: TextEditingController(
            text: state.fromBranchDateTime != null
                ? RestaurantConstants.dateTimeFormat.format(
                    state.fromBranchDateTime!,
                  )
                : '',
          ),
        );
      case CartOrderType.DELIVERY_COMPANY:
        return DeliveryCompanySelector();
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final showAddressCard = state.selectedOrderType == CartOrderType.DELIVERY;
    final selectedPerson =
        state.selectedPerson ??
        (state.persons.isNotEmpty ? state.persons.first : null);
    final saveButtonDisabled =
        !state.canEdit ||
        state.status == CartStatus.saveDineInInvoiceSuccess ||
        state.items.isEmpty ||
        state.selectedOrderType != CartOrderType.DINE_IN;
    final lang = S.of(context);

    return Column(
      children: [
        if (state.isCalculating) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IgnorePointer(
                  ignoring: !state.canEdit && !state.isReturn,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const HeaderInfoCard(),
                      SizedBox(height: spacing.sm),
                      const OrderTypeSelector(),
                      SizedBox(height: spacing.sm),
                      CustomerInfoCard(
                        persons: state.persons,
                        selectedPerson: selectedPerson,
                      ),
                      if (showAddressCard) ...[
                        SizedBox(height: spacing.sm),
                        AddressCard(
                          selectedAddress: state.selectedAddress,
                          addresses:
                              state.selectedPerson?.personAddress ?? const [],
                        ),
                      ],
                      SizedBox(height: spacing.sm),
                      _orderTypeSpecificSection(state),
                      SizedBox(height: spacing.md),
                      ...state.items.asMap().entries.map(
                        (entry) =>
                            CartItemTile(index: entry.key, item: entry.value),
                      ),
                      SizedBox(height: spacing.md),
                      if (state.manualDiscountSettingOn &&
                          state.userCanAddDiscount)
                        DiscountSection(
                          selectedPerson: state.selectedPerson,
                          dynamicIsActive: state.dynamicDiscountIsActive,
                          dynamicDiscountModel: state.activeDiscountModel,
                        ),
                      SizedBox(height: spacing.xxs),
                      const OrderSummaryCard(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!saveButtonDisabled)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.xs,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.read<CartBloc>().add(
                  SaveTableOrderEvent(
                    request: state.toSaveRestaurantPosInvoiceRequest(true),
                  ),
                ),
                icon: const Icon(Icons.save_outlined),
                label: Text(lang.save),
              ),
            ),
          ),
        if (state.canEdit || state.isReturn)
          BottomActionBar(onPartialReturnSuccess: onPartialReturnSuccess),
      ],
    );
  }
}
