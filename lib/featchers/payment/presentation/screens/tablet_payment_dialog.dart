import 'package:apex_restaurant/core/helpers/extensions.dart';
import 'package:apex_restaurant/core/helpers/size_helper.dart';
import 'package:apex_restaurant/core/shared/widgets/retry_state_view.dart';
import 'package:apex_restaurant/core/helpers/helper_methods.dart';
import 'package:apex_restaurant/featchers/cart/data/models/invoice_request.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_bloc.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_event.dart';
import 'package:apex_restaurant/featchers/payment/data/model/payment_request_model.dart';
import 'package:apex_restaurant/featchers/payment/presentation/bloc/payment_bloc.dart';
import 'package:apex_restaurant/featchers/payment/presentation/bloc/payment_event.dart';
import 'package:apex_restaurant/featchers/payment/presentation/bloc/payment_state.dart';
import 'package:apex_restaurant/featchers/payment/presentation/tablet_widgets/amount_summary_row.dart';
import 'package:apex_restaurant/featchers/payment/presentation/tablet_widgets/split_payment_grid.dart';
import 'package:apex_restaurant/featchers/payment/presentation/tablet_widgets/tablet_payment_success.dart';
import 'package:apex_restaurant/featchers/payment/presentation/widgets/bottom_action_buttons.dart';
import 'package:apex_restaurant/featchers/payment/presentation/widgets/payment_method_tabs.dart';
import 'package:apex_restaurant/featchers/payment/presentation/widgets/reference_number_input_field.dart';
import 'package:apex_restaurant/featchers/payment/presentation/widgets/total_amount_card.dart';
import 'package:apex_restaurant/generated/l10n.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TabletPaymentDialog extends StatelessWidget {
  const TabletPaymentDialog({
    super.key,
    required this.invoiceRequestModel,
    this.onPartialReturnSuccess,
    required this.isReturnInvoice,
  });

  final SaveRestaurantPosInvoiceRequest invoiceRequestModel;
  final VoidCallback? onPartialReturnSuccess;
  final bool isReturnInvoice;

  static Future<void> show(
    BuildContext context, {
    required SaveRestaurantPosInvoiceRequest invoiceRequestModel,
    VoidCallback? onPartialReturnSuccess,
    required bool isReturnInvoice,
  }) {
    context.read<PaymentBloc>().add(
      InitializePaymentEvent(
        totalAmount: invoiceRequestModel.invoice.totalInvoicePrice,
      ),
    );
    context.read<PaymentBloc>().add(FetchPaymentMethodsEvent());

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => TabletPaymentDialog(
        invoiceRequestModel: invoiceRequestModel,
        onPartialReturnSuccess: onPartialReturnSuccess,
        isReturnInvoice: isReturnInvoice,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final lang = S.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: spacing.xl,
        vertical: spacing.lg,
      ),
      child: BlocConsumer<PaymentBloc, PaymentState>(
        listener: (context, state) {
          if (state.status == PaymentStatus.success &&
              state.successModel != null) {
            context.read<CartBloc>().add(ClearCartEvent());
          } else if (state.status == PaymentStatus.success &&
              state.partialReturnResponseData != null) {
            HelperMethods.showSnackBar(
              context: context,
              message: lang.invoiceReturnedSuccessfully,
              isError: false,
            );
            context.read<PaymentBloc>().add(ClearPaymentEvent());
            context.pop();
            onPartialReturnSuccess?.call();
          }
          if (state.status == PaymentStatus.error) {
            HelperMethods.showSnackBar(
              context: context,
              message: state.errorMessage ?? lang.somethingWentWrong,
              isError: true,
            );
          }
        },
        builder: (context, state) {
          if (state.status == PaymentStatus.success &&
              state.successModel != null) {
            return Container(
              width: SizeHelper.width! * .50,
              constraints: const BoxConstraints(maxHeight: 680),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(spacing.radiusLg),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(spacing.radiusLg),
                child: TabletPaymentSuccess(model: state.successModel!),
              ),
            );
          }

          return Container(
            width: SizeHelper.width! * .75,
            constraints: const BoxConstraints(maxHeight: 700),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(spacing.radiusLg),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(spacing.radiusLg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: spacing.md,
                      vertical: spacing.sm,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 48),
                        Text(
                          lang.payment,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Content
                  Flexible(
                    child:
                        state.status == PaymentStatus.error &&
                            (state.paymentMethods?.isEmpty ?? true)
                        ? RetryStateView(
                            message: state.errorMessage,
                            onRetry: () => context.read<PaymentBloc>().add(
                              FetchPaymentMethodsEvent(),
                            ),
                          )
                        : state.status == PaymentStatus.paymentMethodLoaded &&
                              (state.paymentMethods?.isEmpty ?? true)
                        ? RetryStateView(
                            isEmpty: true,
                            onRetry: () => context.read<PaymentBloc>().add(
                              FetchPaymentMethodsEvent(),
                            ),
                          )
                        : SingleChildScrollView(
                            padding: EdgeInsets.all(spacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const PaymentMethodTabs(),
                                SizedBox(height: spacing.md),
                                const TotalAmountCard(),
                                SizedBox(height: spacing.md),
                                if (state.selectedMethod ==
                                    PaymentMethodType.split) ...[
                                  SplitPaymentGrid(
                                    paymentMethods: state.paymentMethods ?? [],
                                  ),
                                ] else ...[
                                  const AmountSummaryRow(),
                                  if (state.selectedMethod ==
                                      PaymentMethodType.card) ...[
                                    SizedBox(height: spacing.md),
                                    const ReferenceNumberInputField(),
                                  ],
                                ],
                              ],
                            ),
                          ),
                  ),

                  // Footer
                  BottomActionButtons(
                    state: state,
                    invoiceRequestModel: invoiceRequestModel,
                    isReturnInvoice: isReturnInvoice,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
