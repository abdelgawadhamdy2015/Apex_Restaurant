import 'package:apex_restaurant/core/shared/model/print_kitchen_response.dart';
import 'package:apex_restaurant/featchers/orders/data/model/invoice_report_response.dart';

import '../../data/model/get_pinding_invoice.dart';
import '../../data/model/get_previous_invoice_request.dart';
import '../../data/model/order_model.dart';
import '../../data/model/pinding_invoice_model.dart';
import '../../data/model/previous_invoice_model.dart';
import '../../data/model/restored_invoice_model.dart';

enum OrdersStatus {
  loading,
  failure,
  success,
  printSuccess,
  invoiceReportSuccess,
  invoiceReportFailure,
  invoiceReportLoading,
  printKitchenLoading,
  printKitchenSuccess,
  printKitchenFailure,
}

/// Shared page size for both paginated lists on this screen.
const int kOrdersPageSize = 10;

class OrdersState {
  final OrdersStatus? status;
  final OrderTab activeTab;
  final bool isLoading;
  final List<PreviousInvoiceModel> previousOrders;
  final List<PindingInvoiceModel> pindingInvoices;
  final int? totalPindingCount;
  final int? totalPreviousCount;
  final InvoiceReportResponse? invoiceReport;
  final PrintKitchenResponse? printKitchenResponse;
  final String? errorMessage;
  final bool hasFetchError;
  final bool hasPaginationError;
  final bool canEdite;
  final bool isPending;

  /// Set while a specific held order's restore call is in flight —
  /// lets the card for that exact invoice show a spinner / disable itself.
  final int? restoringInvoiceId;
  final int? restoreErrorInvoiceId;
  final String? restoreErrorMessage;
  final int? invoiceReportErrorId;
  final String? invoiceReportErrorMessage;

  /// Populated once a restore call succeeds. The listener (screen level)
  /// consumes this once, pushes it into CartBloc + navigates, then clears it.
  final RestoredInvoiceModel? restoredInvoice;

  // ---------------- Pagination: Previous Orders ----------------
  final int previousOrdersPage;
  final bool previousOrdersHasMore;
  final bool isLoadingMorePrevious;

  /// Last filters used (invoice code / customer / date range) so
  /// "load more" can request the next page with the same filters.
  final GetPreviousInvoiceRequest? previousOrdersFilter;

  // ---------------- Pagination: Held / Pinding Orders ----------------
  final int pindingInvoicesPage;
  final bool pindingInvoicesHasMore;
  final bool isLoadingMorePinding;
  final GetPindingInvoicesRequest? pindingInvoicesFilter;
  final DateTime? fromDate;
  final DateTime? toDate;
  const OrdersState({
    this.activeTab = OrderTab.previous,
    this.isLoading = false,
    this.previousOrders = const [],
    this.pindingInvoices = const [],
    this.status,
    this.errorMessage,
    this.hasFetchError = false,
    this.hasPaginationError = false,
    this.restoringInvoiceId,
    this.restoreErrorInvoiceId,
    this.restoreErrorMessage,
    this.invoiceReportErrorId,
    this.invoiceReportErrorMessage,
    this.restoredInvoice,
    this.canEdite = false,
    this.previousOrdersPage = 1,
    this.previousOrdersHasMore = true,
    this.isLoadingMorePrevious = false,
    this.previousOrdersFilter,
    this.pindingInvoicesPage = 1,
    this.pindingInvoicesHasMore = true,
    this.isLoadingMorePinding = false,
    this.pindingInvoicesFilter,
    this.isPending = false,
    this.fromDate,
    this.toDate,
    this.totalPindingCount = 0,
    this.totalPreviousCount = 0,
    this.invoiceReport,
    this.printKitchenResponse,
  });

  int get totalPreviouspages => (totalPreviousCount! / 10).ceil();

  OrdersState copyWith({
    OrdersStatus? status,
    OrderTab? activeTab,
    bool? isLoading,
    List<PreviousInvoiceModel>? previousOrders,
    List<PindingInvoiceModel>? pindingInvoices,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? hasFetchError,
    bool? hasPaginationError,
    int? restoringInvoiceId,
    int? restoreErrorInvoiceId,
    String? restoreErrorMessage,
    bool clearRestoreError = false,
    int? invoiceReportErrorId,
    String? invoiceReportErrorMessage,
    bool clearInvoiceReportError = false,
    RestoredInvoiceModel? restoredInvoice,
    bool clearRestoringId = false,
    bool clearRestoredInvoice = false,
    bool? canEdite,
    bool? isPending,
    int? previousOrdersPage,
    bool? previousOrdersHasMore,
    bool? isLoadingMorePrevious,
    GetPreviousInvoiceRequest? previousOrdersFilter,
    int? pindingInvoicesPage,
    bool? pindingInvoicesHasMore,
    bool? isLoadingMorePinding,
    GetPindingInvoicesRequest? pindingInvoicesFilter,
    DateTime? fromDate,
    DateTime? toDate,
    int? totalPindingCount,
    int? totalPreviousCount,
    InvoiceReportResponse? invoiceReport,
    PrintKitchenResponse? printKitchenResponse,
  }) {
    return OrdersState(
      status: status ?? this.status,
      activeTab: activeTab ?? this.activeTab,
      isLoading: isLoading ?? this.isLoading,
      previousOrders: previousOrders ?? this.previousOrders,
      pindingInvoices: pindingInvoices ?? this.pindingInvoices,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      hasFetchError: hasFetchError ?? this.hasFetchError,
      hasPaginationError: hasPaginationError ?? this.hasPaginationError,
      canEdite: canEdite ?? this.canEdite,
      restoringInvoiceId: clearRestoringId
          ? null
          : (restoringInvoiceId ?? this.restoringInvoiceId),
      restoreErrorInvoiceId: clearRestoreError
          ? null
          : (restoreErrorInvoiceId ?? this.restoreErrorInvoiceId),
      restoreErrorMessage: clearRestoreError
          ? null
          : (restoreErrorMessage ?? this.restoreErrorMessage),
      invoiceReportErrorId: clearInvoiceReportError
          ? null
          : (invoiceReportErrorId ?? this.invoiceReportErrorId),
      invoiceReportErrorMessage: clearInvoiceReportError
          ? null
          : (invoiceReportErrorMessage ?? this.invoiceReportErrorMessage),
      restoredInvoice: clearRestoredInvoice
          ? null
          : (restoredInvoice ?? this.restoredInvoice),
      previousOrdersPage: previousOrdersPage ?? this.previousOrdersPage,
      previousOrdersHasMore:
          previousOrdersHasMore ?? this.previousOrdersHasMore,
      isLoadingMorePrevious:
          isLoadingMorePrevious ?? this.isLoadingMorePrevious,
      previousOrdersFilter: previousOrdersFilter ?? this.previousOrdersFilter,
      pindingInvoicesPage: pindingInvoicesPage ?? this.pindingInvoicesPage,
      pindingInvoicesHasMore:
          pindingInvoicesHasMore ?? this.pindingInvoicesHasMore,
      isLoadingMorePinding: isLoadingMorePinding ?? this.isLoadingMorePinding,
      pindingInvoicesFilter:
          pindingInvoicesFilter ?? this.pindingInvoicesFilter,
      isPending: isPending ?? this.isPending,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      totalPindingCount: totalPindingCount ?? this.totalPindingCount,
      totalPreviousCount: totalPreviousCount ?? this.totalPreviousCount,
      invoiceReport: invoiceReport ?? this.invoiceReport,
      printKitchenResponse: printKitchenResponse ?? this.printKitchenResponse,
    );
  }
}
