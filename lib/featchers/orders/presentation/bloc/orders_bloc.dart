import 'package:apex_restaurant/core/shared/usescase/shared_usescase.dart';

import '../../../../core/service/api_result.dart';
import '../../data/model/get_pinding_invoice.dart';
import '../../data/model/get_previous_invoice_request.dart';
import '../../data/model/order_model.dart';
import '../../domain/usescase/orders_usescase.dart';
import 'orders_event.dart';
import 'orders_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final GetPindingInvoicesUseCase getPindingInvoicesUseCase;
  final GetPreviousOrdersUseCase getPreviousOrdersUseCase;

  final GetPosInvoiceDataByIdUseCase getPosInvoiceDataByIdUseCase;
  final DeleteHeldOrderUseCase deleteHeldOrderUseCase;
  final GetInvoiceReportUseCase getInvoiceReportUseCase;
  final PrintKitchenUseCase printKitchenUseCase;
  OrdersBloc({
    required this.getPindingInvoicesUseCase,
    required this.getPosInvoiceDataByIdUseCase,
    required this.deleteHeldOrderUseCase,
    required this.getPreviousOrdersUseCase,
    required this.getInvoiceReportUseCase,
    required this.printKitchenUseCase,
  }) : super(const OrdersState()) {
    on<SwitchTabEvent>((event, emit) {
      emit(state.copyWith(activeTab: event.tab));
      if (state.activeTab == OrderTab.held) {
        add(FetchPindingInvoicesEvent(request: state.pindingInvoicesFilter));
      }
    });
    on<PrintKitchenReportEvent>(_onPrintKitchenReport);
    on<SelectDateEvent>((event, emit) {
      emit(
        state.copyWith(
          fromDate: event.isFrom ? event.dateTime : null,
          toDate: event.isFrom ? null : event.dateTime,
        ),
      );
    });

    on<FetchPreviousInvoicesEvent>(_onPreviousInvoices);
    on<LoadMorePreviousInvoicesEvent>(_onLoadMorePrevious);

    on<GetInvoiceReportEvent>(_onInvoiceReport);
    on<FetchPindingInvoicesEvent>(_onPindingInvoices);
    on<LoadMorePindingInvoicesEvent>(_onLoadMorePinding);

    on<DeleteOrderEvent>((event, emit) async {
      await deleteHeldOrderUseCase(
        id: event.id,
        foodTableId: event.foodTableId,
      );
      add(FetchPindingInvoicesEvent(request: state.pindingInvoicesFilter));
    });
    on<RestoreOrderEvent>(_onRestoreOrder);
    on<ClearRestoredInvoiceEvent>((event, emit) {
      emit(state.copyWith(clearRestoredInvoice: true));
    });
  }

  // ---------------------------------------------------------------------
  // Previous Orders (paginated)
  // ---------------------------------------------------------------------

  GetPreviousInvoiceRequest _withPage(
    GetPreviousInvoiceRequest? base,
    int page,
  ) {
    return GetPreviousInvoiceRequest(
      pageNumber: page,
      pageSize: kOrdersPageSize,
      fromDate: base?.fromDate,
      toDate: base?.toDate,
      invoiceCode: base?.invoiceCode,
      personName: base?.personName,
    );
  }

  Future<void> _onPreviousInvoices(
    FetchPreviousInvoicesEvent event,
    Emitter<OrdersState> emit,
  ) async {
    final request = _withPage(event.request, event.request.pageNumber ?? 1);
    emit(
      state.copyWith(
        status: OrdersStatus.loading,
        previousOrdersFilter: request,
        previousOrdersPage: request.pageNumber,
        previousOrdersHasMore: true,
        clearErrorMessage: true,
        hasFetchError: false,
        hasPaginationError: false,
      ),
    );
    try {
      final response = await getPreviousOrdersUseCase(request: request);
      response.when(
        success: (data) {
          if (data.result == 1) {
            final items = data.data ?? [];
            emit(
              state.copyWith(
                previousOrders: items,
                isLoading: false,
                totalPreviousCount: data.totalCount,
                status: OrdersStatus.success,
                previousOrdersHasMore: items.length >= kOrdersPageSize,
                clearErrorMessage: true,
                hasFetchError: false,
                hasPaginationError: false,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data.errorMessageAr,
                isLoading: false,
                status: OrdersStatus.failure,
                hasFetchError: true,
                hasPaginationError: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              isLoading: false,
              status: OrdersStatus.failure,
              hasFetchError: true,
              hasPaginationError: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          previousOrders: const [],
          errorMessage: e.toString(),
          isLoading: false,
          status: OrdersStatus.failure,
          hasFetchError: true,
          hasPaginationError: false,
        ),
      );
    }
  }

  Future<void> _onLoadMorePrevious(
    LoadMorePreviousInvoicesEvent event,
    Emitter<OrdersState> emit,
  ) async {
    if (state.isLoadingMorePrevious || !state.previousOrdersHasMore) return;

    final nextPage = state.previousOrdersPage + 1;
    final request = _withPage(state.previousOrdersFilter, nextPage);

    emit(
      state.copyWith(
        isLoadingMorePrevious: true,
        clearErrorMessage: true,
        hasFetchError: false,
        hasPaginationError: false,
      ),
    );
    try {
      final response = await getPreviousOrdersUseCase(request: request);
      response.when(
        success: (data) {
          if (data.result == 1) {
            final newItems = data.data ?? [];
            emit(
              state.copyWith(
                previousOrders: [...state.previousOrders, ...newItems],
                previousOrdersPage: nextPage,
                previousOrdersHasMore: newItems.length >= kOrdersPageSize,
                isLoadingMorePrevious: false,
                clearErrorMessage: true,
                hasFetchError: false,
                hasPaginationError: false,
              ),
            );
          } else {
            emit(
              state.copyWith(
                isLoadingMorePrevious: false,
                errorMessage: data.errorMessageAr,
                hasPaginationError: true,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              isLoadingMorePrevious: false,
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              hasPaginationError: true,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMorePrevious: false,
          errorMessage: e.toString(),
          hasPaginationError: true,
        ),
      );
    }
  }

  // ---------------------------------------------------------------------
  // Held / Pinding Orders (paginated)
  // ---------------------------------------------------------------------

  GetPindingInvoicesRequest _withPindingPage(
    GetPindingInvoicesRequest? base,
    int page,
  ) {
    return GetPindingInvoicesRequest(
      foodTableId: base?.foodTableId,
      pageNumber: page,
      pageSize: kOrdersPageSize,
    );
  }

  Future<void> _onPindingInvoices(
    FetchPindingInvoicesEvent event,
    Emitter<OrdersState> emit,
  ) async {
    final request = _withPindingPage(event.request, 1);
    emit(
      state.copyWith(
        status: OrdersStatus.loading,
        pindingInvoicesFilter: request,
        pindingInvoicesPage: 1,
        pindingInvoicesHasMore: true,
        clearErrorMessage: true,
        hasFetchError: false,
        hasPaginationError: false,
      ),
    );
    try {
      final response = await getPindingInvoicesUseCase(request: request);
      response.when(
        success: (data) {
          if (data.result == 1) {
            final items = data.data ?? [];
            emit(
              state.copyWith(
                pindingInvoices: items,
                totalPindingCount: data.totalCount,
                isLoading: false,
                status: OrdersStatus.success,
                pindingInvoicesHasMore: items.length >= kOrdersPageSize,
                clearErrorMessage: true,
                hasFetchError: false,
                hasPaginationError: false,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data.errorMessageAr,
                isLoading: false,
                status: OrdersStatus.failure,
                hasFetchError: true,
                hasPaginationError: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              isLoading: false,
              status: OrdersStatus.failure,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          pindingInvoices: const [],
          errorMessage: e.toString(),
          isLoading: false,
          status: OrdersStatus.failure,
          hasFetchError: true,
          hasPaginationError: false,
        ),
      );
    }
  }

  Future<void> _onLoadMorePinding(
    LoadMorePindingInvoicesEvent event,
    Emitter<OrdersState> emit,
  ) async {
    if (state.isLoadingMorePinding || !state.pindingInvoicesHasMore) return;

    final nextPage = state.pindingInvoicesPage + 1;
    final request = _withPindingPage(state.pindingInvoicesFilter, nextPage);

    emit(
      state.copyWith(
        isLoadingMorePinding: true,
        clearErrorMessage: true,
        hasFetchError: false,
        hasPaginationError: false,
      ),
    );
    try {
      final response = await getPindingInvoicesUseCase(request: request);
      response.when(
        success: (data) {
          if (data.result == 1) {
            final newItems = data.data ?? [];
            emit(
              state.copyWith(
                pindingInvoices: [...state.pindingInvoices, ...newItems],
                pindingInvoicesPage: nextPage,
                pindingInvoicesHasMore: newItems.length >= kOrdersPageSize,
                isLoadingMorePinding: false,
                clearErrorMessage: true,
                hasFetchError: false,
                hasPaginationError: false,
              ),
            );
          } else {
            emit(
              state.copyWith(
                isLoadingMorePinding: false,
                errorMessage: data.errorMessageAr,
                hasPaginationError: true,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              isLoadingMorePinding: false,
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              hasPaginationError: true,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMorePinding: false,
          errorMessage: e.toString(),
          hasPaginationError: true,
        ),
      );
    }
  }

  Future<void> _onRestoreOrder(
    RestoreOrderEvent event,
    Emitter<OrdersState> emit,
  ) async {
    emit(
      state.copyWith(
        restoringInvoiceId: event.invoiceId,
        clearRestoreError: true,
      ),
    );

    try {
      final response = await getPosInvoiceDataByIdUseCase(
        event.invoiceId,
        false,
      );
      response.when(
        success: (data) {
          if (data.result == 1 && data.data != null) {
            emit(
              state.copyWith(
                status: OrdersStatus.success,
                restoredInvoice: data.data,
                clearRestoringId: true,
                clearRestoreError: true,
                canEdite: event.canEdite,
                isPending: event.isPending,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: OrdersStatus.failure,
                errorMessage: data.errorMessageAr ?? 'فشل استرجاع الفاتورة',
                restoreErrorInvoiceId: event.invoiceId,
                restoreErrorMessage:
                    data.errorMessageAr ?? 'فشل استرجاع الفاتورة',
                clearRestoringId: true,
              ),
            );
          }
        },
        failure: (err) {
          emit(
            state.copyWith(
              status: OrdersStatus.failure,
              errorMessage:
                  err.apiErrorModel.errorMessageAr ?? 'خطأ في الاتصال بالخادم',
              restoreErrorInvoiceId: event.invoiceId,
              restoreErrorMessage:
                  err.apiErrorModel.errorMessageAr ?? 'خطأ في الاتصال بالخادم',
              clearRestoringId: true,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OrdersStatus.failure,
          errorMessage: 'حدث خطأ غير متوقع أثناء استرجاع الفاتورة',
          restoreErrorInvoiceId: event.invoiceId,
          restoreErrorMessage: 'حدث خطأ غير متوقع أثناء استرجاع الفاتورة',
          clearRestoringId: true,
        ),
      );
    }

    add(FetchPindingInvoicesEvent(request: state.pindingInvoicesFilter));
  }

  Future<void> _onInvoiceReport(
    GetInvoiceReportEvent event,
    Emitter<OrdersState> emit,
  ) async {
    emit(
      state.copyWith(
        status: OrdersStatus.invoiceReportLoading,
        isLoading: true,
        clearInvoiceReportError: true,
      ),
    );
    try {
      final response = await getInvoiceReportUseCase(request: event.request);
      response.when(
        success: (data) {
          if (data?.result != null && data!.result != 0) {
            emit(
              state.copyWith(
                status: OrdersStatus.invoiceReportSuccess,
                invoiceReport: data,
                isLoading: false,
                clearInvoiceReportError: true,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: OrdersStatus.invoiceReportFailure,
                errorMessage: data?.errorMessageAr ?? 'فشل استرجاع التقرير',
                invoiceReportErrorId: event.request.invoiceId,
                invoiceReportErrorMessage:
                    data?.errorMessageAr ?? 'فشل استرجاع التقرير',
                isLoading: false,
              ),
            );
          }
        },
        failure: (err) {
          emit(
            state.copyWith(
              status: OrdersStatus.invoiceReportFailure,
              errorMessage:
                  err.apiErrorModel.errorMessageAr ?? 'خطأ في الاتصال بالخادم',
              invoiceReportErrorId: event.request.invoiceId,
              invoiceReportErrorMessage:
                  err.apiErrorModel.errorMessageAr ?? 'خطأ في الاتصال بالخادم',
              isLoading: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OrdersStatus.invoiceReportFailure,
          errorMessage: 'حدث خطأ غير متوقع أثناء استرجاع التقرير',
          invoiceReportErrorId: event.request.invoiceId,
          invoiceReportErrorMessage: 'حدث خطأ غير متوقع أثناء استرجاع التقرير',
          isLoading: false,
        ),
      );
    }
  }

  Future<void> _onPrintKitchenReport(
    PrintKitchenReportEvent event,
    Emitter<OrdersState> emit,
  ) async {
    emit(
      state.copyWith(status: OrdersStatus.printKitchenLoading, isLoading: true),
    );
    try {
      final response = await printKitchenUseCase(request: event.request);
      response.when(
        success: (data) {
          if (data.result != null && data.result == 1) {
            emit(
              state.copyWith(
                status: OrdersStatus.printKitchenSuccess,
                printKitchenResponse: data.data,
                isLoading: false,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: OrdersStatus.printKitchenFailure,
                errorMessage: data.errorMessageAr ?? 'فشل استرجاع تقرير المطبخ',
                isLoading: false,
              ),
            );
          }
        },
        failure: (err) {
          emit(
            state.copyWith(
              status: OrdersStatus.printKitchenFailure,
              errorMessage:
                  err.apiErrorModel.errorMessageAr ?? 'خطأ في الاتصال بالخادم',
              isLoading: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OrdersStatus.printKitchenFailure,
          errorMessage: 'حدث خطأ غير متوقع أثناء استرجاع تقرير المطبخ',
          isLoading: false,
        ),
      );
    }
  }
}
