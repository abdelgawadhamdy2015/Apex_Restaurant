import 'package:apex_restaurant/core/themes/app_spacing_theme.dart';
import 'package:apex_restaurant/core/helpers/helper_methods.dart';
import 'package:apex_restaurant/core/shared/model/print_kitchen_request.dart';
import 'package:apex_restaurant/core/shared/widgets/retry_state_view.dart';
import '../../data/model/invoice_report_request.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/helpers/extensions.dart';
import '../../../../core/helpers/restaurant_constants.dart';
import '../../../../core/shared/widgets/date_text_field.dart';
import '../../../../generated/l10n.dart';
import '../../data/model/get_previous_invoice_request.dart';
import '../../data/model/previous_invoice_model.dart';
import '../bloc/orders_bloc.dart';
import '../bloc/orders_event.dart';
import '../bloc/orders_state.dart';

class PreviousOrdersTabletView extends StatefulWidget {
  const PreviousOrdersTabletView({super.key});

  @override
  State<PreviousOrdersTabletView> createState() =>
      _PreviousOrdersTabletViewState();
}

class _PreviousOrdersTabletViewState extends State<PreviousOrdersTabletView> {
  int? _waitingForReportInvoiceId;
  PreviousInvoiceModel? _waitingForReportOrder;

  void _showPrintDialog(BuildContext context, PreviousInvoiceModel order) {
    final orderState = context.read<OrdersBloc>().state;
    HelperMethods.showPrintDialog(
      context: context,
      title: S.of(context).print,
      kitchenTitle: S.of(context).btnPrintKitchen,
      receiptTitle: S.of(context).btnPrintReceipt,
      receiptFileName: 'Receipt_${order.invoiceCode}.pdf',
      onPrintKitchen: () {
        setState(() {
          _waitingForReportInvoiceId = order.invoiceId;
          _waitingForReportOrder = order;
        });
        context.read<OrdersBloc>().add(
          PrintKitchenReportEvent(
            request: PrintKitchenRequest(invoiceId: order.invoiceId ?? 0),
          ),
        );
      },
      onPrintReceipt: () {
        HelperMethods.printDirectPdf(
          context,
          orderState.invoiceReport?.fileUrl,
          'Receipt_${order.invoiceCode}.pdf',
        );
      },
    );
  }

  late final TextEditingController _invoiceController;
  late final TextEditingController _customerController;
  late final TextEditingController _fromDateController;
  late final TextEditingController _toDateController;

  @override
  void initState() {
    super.initState();
    _invoiceController = TextEditingController();
    _customerController = TextEditingController();
    _fromDateController = TextEditingController();
    _toDateController = TextEditingController();
  }

  @override
  void dispose() {
    _invoiceController.dispose();
    _customerController.dispose();
    _fromDateController.dispose();
    _toDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final l10n = S.of(context);

    return BlocListener<OrdersBloc, OrdersState>(
      listenWhen: (previous, current) =>
          _waitingForReportInvoiceId != null &&
          previous.status != current.status &&
          (current.status == OrdersStatus.invoiceReportSuccess ||
              current.status == OrdersStatus.invoiceReportFailure ||
              current.status == OrdersStatus.printKitchenSuccess ||
              current.status == OrdersStatus.printKitchenFailure),
      listener: (context, state) {
        //final invoiceId = _waitingForReportInvoiceId;
        final waitingOrder = _waitingForReportOrder;
        _waitingForReportInvoiceId = null;
        _waitingForReportOrder = null;
        if (state.status == OrdersStatus.invoiceReportSuccess &&
            waitingOrder != null) {
          _showPrintDialog(context, waitingOrder);
        } else if (state.status == OrdersStatus.invoiceReportFailure ||
            state.status == OrdersStatus.printKitchenFailure) {
          HelperMethods.showSnackBar(
            context: context,
            message: state.errorMessage ?? S.of(context).somethingWentWrong,
            isError: true,
          );
        } else if (state.status == OrdersStatus.printKitchenSuccess) {
          HelperMethods.showSnackBar(
            context: context,
            message: state.errorMessage ?? S.of(context).savedSuccessfully,
            isError: false,
          );
        }
      },
      child: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          return Column(
            children: [
              // Top Inline Filter Bar
              _buildSearchFilterBar(context, theme, spacing, l10n),
              SizedBox(height: spacing.md),

              // Data Table & Pagination Container
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(spacing.radiusLg),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    _buildTableHeader(theme, spacing, l10n),
                    const Divider(height: 1),
                    if (state.previousOrders.isEmpty)
                      Padding(
                        padding: EdgeInsets.all(spacing.lg),
                        child: state.status == OrdersStatus.loading
                            ? const Center(child: CircularProgressIndicator())
                            : RetryStateView(
                                isEmpty: !state.hasFetchError,
                                message: state.hasFetchError
                                    ? state.errorMessage
                                    : null,
                                onRetry: () => context.read<OrdersBloc>().add(
                                  FetchPreviousInvoicesEvent(
                                    request:
                                        state.previousOrdersFilter ??
                                        GetPreviousInvoiceRequest(
                                          pageNumber: 1,
                                          pageSize: kOrdersPageSize,
                                        ),
                                  ),
                                ),
                              ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.previousOrders.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          return _buildTableRow(
                            context,
                            theme,
                            spacing,
                            l10n,
                            state.previousOrders[index],
                          );
                        },
                      ),
                    const Divider(height: 1),
                    _buildPaginationFooter(theme, spacing, state, l10n),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Horizontal Filter Bar matching tablet mockup
  Widget _buildSearchFilterBar(
    BuildContext context,
    ThemeData theme,
    AppSpacing spacing,
    S lang,
  ) {
    return Container(
      padding: EdgeInsets.all(spacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(spacing.radiusLg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          // Search Button
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => _triggerSearch(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(spacing.radiusMd),
                ),
              ),
              icon: const Icon(Icons.search, color: Colors.white, size: 18),
              label: Text(
                lang.search,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          SizedBox(width: spacing.sm),

          // From Date
          Expanded(
            child: DateTextField(
              label: lang.fromDate,
              controller: _fromDateController,
              type: DateTextFieldType.date,
              onTap: () async {
                final date = await DateTextField.pickDateTime(
                  context,
                  type: DateTextFieldType.date,
                );
                if (date != null) {
                  context.read<OrdersBloc>().add(
                    SelectDateEvent(dateTime: date, isFrom: true),
                  );
                  _fromDateController.text = RestaurantConstants.dateFormat
                      .format(date);
                }
              },
            ),
          ),
          SizedBox(width: spacing.sm),

          // To Date
          Expanded(
            child: DateTextField(
              label: lang.toDate,
              controller: _toDateController,
              type: DateTextFieldType.date,
              onTap: () async {
                final date = await DateTextField.pickDateTime(
                  context,
                  type: DateTextFieldType.date,
                );
                if (date != null) {
                  context.read<OrdersBloc>().add(
                    SelectDateEvent(dateTime: date, isFrom: false),
                  );
                  _toDateController.text = RestaurantConstants.dateFormat
                      .format(date);
                }
              },
            ),
          ),
          SizedBox(width: spacing.sm),

          // Customer Name
          Expanded(
            child: TextField(
              controller: _customerController,
              decoration: InputDecoration(
                hintText: lang.customerNameHint,
                fillColor: theme.colorScheme.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),
          SizedBox(width: spacing.sm),

          // Invoice Number
          Expanded(
            child: TextField(
              controller: _invoiceController,
              decoration: InputDecoration(
                hintText: lang.invoiceNumberHint,
                fillColor: theme.colorScheme.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Table Headers
  Widget _buildTableHeader(ThemeData theme, AppSpacing spacing, S l10n) {
    return Container(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      padding: EdgeInsets.symmetric(
        horizontal: spacing.md,
        vertical: spacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              l10n.invoiceNumberLabel,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              l10n.date,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              l10n.customer,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              l10n.total,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            width: 110,
            child: Center(
              child: Text(
                l10n.orderDetails,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Individual Table Row
  Widget _buildTableRow(
    BuildContext context,
    ThemeData theme,
    AppSpacing spacing,
    S l10n,
    PreviousInvoiceModel order,
  ) {
    final invoiceCode = order.invoiceCode ?? '';
    final invoiceDate = order.invoiceDate;
    final personName = order.personNameAr ?? '';
    final totalAmount = order.totalAmount ?? 0.0;

    final formattedDate = invoiceDate != null
        ? '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(invoiceDate))} ${invoiceDate.year}-${invoiceDate.month.toString().padLeft(2, '0')}-${invoiceDate.day.toString().padLeft(2, '0')}'
        : '';

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.md,
        vertical: spacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              invoiceCode,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(formattedDate, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            flex: 2,
            child: Text(personName, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            flex: 2,
            child: Text(
              l10n.priceWithCurrency(totalAmount.toStringAsFixed(2)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Inline GET retry stays on the same previous-order row.
          BlocBuilder<OrdersBloc, OrdersState>(
            buildWhen: (previous, current) =>
                previous.restoreErrorInvoiceId !=
                    current.restoreErrorInvoiceId ||
                previous.restoreErrorMessage != current.restoreErrorMessage ||
                previous.invoiceReportErrorId != current.invoiceReportErrorId ||
                previous.invoiceReportErrorMessage !=
                    current.invoiceReportErrorMessage,
            builder: (context, state) {
              final restoreFailed =
                  state.restoreErrorInvoiceId == order.invoiceId;
              final reportFailed =
                  state.invoiceReportErrorId == order.invoiceId;
              if (!restoreFailed && !reportFailed) {
                return const SizedBox.shrink();
              }
              return SizedBox(
                width: 190,
                child: RetryStateView(
                  message: reportFailed
                      ? state.invoiceReportErrorMessage
                      : state.restoreErrorMessage,
                  onRetry: () {
                    if (reportFailed) {
                      setState(() {
                        _waitingForReportInvoiceId = order.invoiceId;
                        _waitingForReportOrder = order;
                      });
                      context.read<OrdersBloc>().add(
                        GetInvoiceReportEvent(
                          request: InvoiceReportRequest(
                            invoiceId: order.invoiceId ?? 0,
                          ),
                        ),
                      );
                    } else {
                      context.read<OrdersBloc>().add(
                        RestoreOrderEvent(
                          invoiceId: order.invoiceId ?? 0,
                          canEdite: false,
                          isPending: false,
                        ),
                      );
                    }
                  },
                ),
              );
            },
          ),
          // Action Buttons: Preview & Print
          SizedBox(
            width: 110,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildIconButton(
                  icon: Icons.visibility_outlined,
                  color: theme.colorScheme.primary,
                  backgroundColor: theme.colorScheme.primary.withValues(
                    alpha: 0.12,
                  ),
                  onPressed: _waitingForReportInvoiceId != null
                      ? null
                      : () {
                          context.read<OrdersBloc>().add(
                            RestoreOrderEvent(
                              invoiceId: order.invoiceId ?? 0,
                              canEdite: false,
                            ),
                          );
                        },
                ),
                SizedBox(width: spacing.xs),
                _buildIconButton(
                  icon: Icons.print_outlined,
                  color: const Color(0xFFD97706),
                  backgroundColor: const Color(0xFFFEF3C7),
                  onPressed: _waitingForReportInvoiceId != null
                      ? null
                      : () {
                          setState(() {
                            _waitingForReportInvoiceId = order.invoiceId;
                            _waitingForReportOrder = order;
                          });
                          context.read<OrdersBloc>().add(
                            GetInvoiceReportEvent(
                              request: InvoiceReportRequest(
                                invoiceId: order.invoiceId ?? 0,
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required VoidCallback? onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  // Footer Pagination Control
  Widget _buildPaginationFooter(
    ThemeData theme,
    AppSpacing spacing,
    OrdersState state,
    S lang,
  ) {
    final totalPages = state.totalPreviouspages;
    final currentPage = state.previousOrdersPage;

    return Padding(
      padding: EdgeInsets.all(spacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: SizedBox(
              height: 32,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                itemCount: totalPages + 2, // +2 for '<' and '>'
                itemBuilder: (context, index) {
                  // Previous button '<'
                  if (index == 0) {
                    final canGoPrevious = currentPage > 1;
                    return _buildPageButton(
                      '<',
                      enabled: canGoPrevious,
                      onPressed: canGoPrevious
                          ? () => _fetchPage(context, currentPage - 1)
                          : () {},
                    );
                  }

                  // Next button '>'
                  if (index == totalPages + 1) {
                    final canGoNext = currentPage < totalPages;
                    return _buildPageButton(
                      '>',
                      enabled: canGoNext,
                      onPressed: canGoNext
                          ? () => _fetchPage(context, currentPage + 1)
                          : () {},
                    );
                  }

                  // Page Numbers (1 to totalPages)
                  final pageNumber = index;
                  final isSelected = pageNumber == currentPage;

                  return _buildPageButton(
                    '$pageNumber',
                    selected: isSelected,
                    enabled: !isSelected,
                    onPressed: () => _fetchPage(context, pageNumber),
                  );
                },
              ),
            ),
          ),
          Text(
            '${lang.totalInvoices}: ${state.totalPreviousCount ?? 0}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageButton(
    String text, {
    bool selected = false,
    bool enabled = true,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF005DB9) : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: selected
                    ? const Color(0xFF005DB9)
                    : Colors.grey.shade300,
              ),
            ),
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : (enabled ? Colors.black87 : Colors.grey),
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _fetchPage(BuildContext context, int page) {
    final bloc = context.read<OrdersBloc>();
    final invoiceCode = _invoiceController.text.trim();
    final personName = _customerController.text.trim();

    bloc.add(
      FetchPreviousInvoicesEvent(
        request: GetPreviousInvoiceRequest(
          pageNumber: page,
          pageSize: kOrdersPageSize,
          invoiceCode: invoiceCode.isEmpty ? null : invoiceCode,
          personName: personName.isEmpty ? null : personName,
          fromDate: bloc.state.fromDate,
          toDate: bloc.state.toDate,
        ),
      ),
    );
  }

  void _triggerSearch(BuildContext context) {
    _fetchPage(context, 1);
  }
}
