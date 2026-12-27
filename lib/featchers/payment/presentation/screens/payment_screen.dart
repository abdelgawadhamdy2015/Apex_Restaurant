import 'package:apex_restaurant/core/router/routes.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_bloc.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_event.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/helpers/helper_methods.dart';
import '../../../../core/shared/widgets/custom_app_bar.dart';
import '../../../../core/shared/widgets/retry_state_view.dart';
import '../../../cart/data/models/invoice_request.dart';
import '../../data/model/payment_request_model.dart';
import '../bloc/payment_bloc.dart';
import '../bloc/payment_event.dart';
import '../bloc/payment_state.dart';
import '../widgets/bottom_action_buttons.dart';
import '../widgets/due_amount_card.dart';
import '../widgets/paid_amount_input_field.dart';
import '../widgets/payment_method_tabs.dart';
import '../widgets/payment_success.dart';
import '../widgets/reference_number_input_field.dart';
import '../widgets/remaining_amount_card.dart';
import '../widgets/split_methods_list.dart';
import '../widgets/total_amount_card.dart';
import '../../../../generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.invoiceRequestModel,
    required this.isReturnInvoice,
  });

  final SaveRestaurantPosInvoiceRequest invoiceRequestModel;
  final bool isReturnInvoice;
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentBloc>().add(
        InitializePaymentEvent(
          totalAmount: widget.invoiceRequestModel.invoice.totalInvoicePrice,
        ),
      );
      context.read<PaymentBloc>().add(FetchPaymentMethodsEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final lang = S.of(context);

    return PopScope(
      canPop: false,
      child: BlocConsumer<PaymentBloc, PaymentState>(
        listener: (context, state) {
          if (state.status == PaymentStatus.error) {
            HelperMethods.showSnackBar(
              context: context,
              message: state.errorMessage ?? lang.somethingWentWrong,
              isError: true,
            );
          } else if (state.status == PaymentStatus.success &&
              state.successModel != null) {
            HelperMethods.showSnackBar(
              context: context,
              message: state.errorMessage ?? lang.paymentSuccess,
              isError: false,
            );
            context.read<CartBloc>().add(ClearCartEvent());
          } else if (state.status == PaymentStatus.success &&
              state.partialReturnResponseData != null) {
            HelperMethods.showSnackBar(
              context: context,
              message: lang.invoiceReturnedSuccessfully,
              isError: false,
            );
            context.pushReplacementNamed(Routes.posScreen);
          }
        },
        builder: (context, state) {
          if (state.status == PaymentStatus.success) {
            context.read<CartBloc>().add(ClearCartEvent());
            if (state.successModel != null) {
              return PaymentSuccess(model: state.successModel!);
            }
          } else if (state.status == PaymentStatus.error &&
              state.additionData?.isNotEmpty == true) {
            context.read<CartBloc>().add(
              SetItemsHasErrorsEvent(additionData: state.additionData ?? []),
            );
          }

          return Scaffold(
            backgroundColor: theme.colorScheme.surface,
            appBar: CustomAppBar(
              title: lang.payment,
              centerTitle: true,
              showBackButton: false,
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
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
                                const TotalAmountCard(),
                                SizedBox(height: spacing.md),
                                const PaymentMethodTabs(),
                                SizedBox(height: spacing.md),
                                const DueAmountCard(),
                                SizedBox(height: spacing.md),
                                if (state.selectedMethod ==
                                    PaymentMethodType.split) ...[
                                  SplitMethodsList(
                                    paymentMethods: state.paymentMethods ?? [],
                                  ),
                                ] else ...[
                                  const PaidAmountInputField(),
                                  SizedBox(height: spacing.md),
                                  if (state.selectedMethod ==
                                      PaymentMethodType.cash)
                                    const RemainingAmountCard()
                                  else if (state.selectedMethod ==
                                      PaymentMethodType.card)
                                    const ReferenceNumberInputField(),
                                ],
                              ],
                            ),
                          ),
                  ),
                  BottomActionButtons(
                    state: state,

                    invoiceRequestModel: widget.invoiceRequestModel,
                    isReturnInvoice: widget.isReturnInvoice,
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
