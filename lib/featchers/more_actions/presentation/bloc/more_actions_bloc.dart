import 'dart:async';

import 'package:apex_restaurant/core/service/api_error_handler.dart';
import 'package:apex_restaurant/core/shared/model/return_response.dart';
import 'package:apex_restaurant/core/shared/usescase/shared_usescase.dart';
import 'package:apex_restaurant/featchers/more_actions/domain/usescase/more_actions_usescase.dart';
import 'package:apex_restaurant/featchers/more_actions/presentation/bloc/more_actions_event.dart';
import 'package:apex_restaurant/featchers/more_actions/presentation/bloc/more_actions_state.dart';
import 'package:apex_restaurant/featchers/orders/domain/usescase/orders_usescase.dart';

import '../../../../core/service/api_result.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class MoreActionsBloc extends Bloc<MoreActionsEvent, MoreActionsState> {
  final GetAllPOSInvoicesUseCase getAllPOSInvoicesUseCase;
  final GetPosInvoiceDataByIdUseCase getPosInvoiceDataByIdUseCase;
  final AddCashTransactionForSessionUseCase addCashTransactionForSessionUseCase;
  final GetCashTransactionForSessionUseCase getCashTransactionForSessionUseCase;
  final GetInvoiceAccreditingDataUseCase getInvoiceAccreditingDataUseCase;
  final AccreditePOSInvoicesUseCase accreditePOSInvoicesUseCase;
  final SaveRestaurantPosReturnInvoiceUseCase
  saveRestaurantPosReturnInvoiceUseCase;

  MoreActionsBloc({
    required this.getAllPOSInvoicesUseCase,
    required this.getPosInvoiceDataByIdUseCase,
    required this.addCashTransactionForSessionUseCase,
    required this.getCashTransactionForSessionUseCase,
    required this.getInvoiceAccreditingDataUseCase,
    required this.accreditePOSInvoicesUseCase,
    required this.saveRestaurantPosReturnInvoiceUseCase,
  }) : super(
         const MoreActionsState(
           status: MoreActionsStatus.initial,
           invoices: [],
         ),
       ) {
    on<FetchAllInvoicesEvent>(_onFetchInvoices);
    on<FetchAllInvoicesAcreditDataEvent>(_onFetchInvoicesAcredit);
    on<FetchInvoiceByIdEvent>(_onFetchInvoiceById);
    on<SaveRestaurantPosReturnInvoiceEvent>(_onAddPOSTotalReturn);

    on<AccreditePOSInvoicesEvent>(_acreditPosInvoice);
    on<SelectInvoiceDateEvent>(
      (event, emit) => emit(state.copyWith(invoiceDate: event.invoiceDate)),
    );
    on<AddCashTransactionForSessionEvent>(_onAddCashTransactionForSession);

    on<FetchCashTransactionForSessionEvent>(_onFetchCashTransactionForSession);
    on<ChangeActiveTabEvent>(
      (event, emit) => emit(state.copyWith(activeTab: event.activeTab)),
    );
  }

  Future<void> _onFetchInvoiceById(
    FetchInvoiceByIdEvent event,
    Emitter<MoreActionsState> emit,
  ) async {
    emit(state.copyWith(clearFetchError: true, status: MoreActionsStatus.loadingPartialReturn));
    try {
      final response = await getPosInvoiceDataByIdUseCase(
        event.invoiceId,
        true,
      );
      response.when(
        success: (data) {
          if (data.result == 1) {
            final invoice = data.data;
            emit(
              state.copyWith(
                returnedInvoice: invoice,
                status: MoreActionsStatus.successPartialReturn,
                isFullReturn: false,
                clearErrorMessage: true,
                clearFetchError: true,
                clearFailedInvoiceId: true,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data.errorMessageAr,
                returnedInvoice: null,
                status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.invoiceById,
              failedInvoiceId: event.invoiceId,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.invoiceById,
              failedInvoiceId: event.invoiceId,
              isFullReturn: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          returnedInvoice: null,
          errorMessage: ErrorHandler.handle(e).apiErrorModel.errorMessageAr,
          status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.invoiceById,
              failedInvoiceId: event.invoiceId,
          isFullReturn: false,
        ),
      );
    }
  }

  Future<void> _onAddPOSTotalReturn(
    SaveRestaurantPosReturnInvoiceEvent event,
    Emitter<MoreActionsState> emit,
  ) async {
    emit(state.copyWith(clearFetchError: true, status: MoreActionsStatus.loadingFullReturn));

    try {
      final response = await saveRestaurantPosReturnInvoiceUseCase(
        request: event.request,
      );
      response.when(
        success: (data) {
          if (data?.result == 1) {
            final invoices = state.invoices
                .where(
                  (invoice) =>
                      invoice.invoiceId != event.request.originalInvoiceId,
                )
                .toList();
            emit(
              state.copyWith(
                invoices: invoices,
                returnResponseData: data?.data,
                printResponseData: data?.printingData ?? PrintResponseData(),
                status: MoreActionsStatus.successFullReturn,
                isFullReturn: true,
                clearErrorMessage: true,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data?.errorMessageAr,
                returnedInvoice: null,
                status: MoreActionsStatus.failure,
                isFullReturn: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              status: MoreActionsStatus.failure,
              isFullReturn: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          returnedInvoice: null,
          errorMessage: ErrorHandler.handle(e).apiErrorModel.errorMessageAr,
          status: MoreActionsStatus.failure,
          isFullReturn: false,
        ),
      );
    }
  }

  Future<void> _onFetchInvoices(
    FetchAllInvoicesEvent event,
    Emitter<MoreActionsState> emit,
  ) async {
    emit(state.copyWith(clearFetchError: true, status: MoreActionsStatus.loading));

    try {
      final response = await getAllPOSInvoicesUseCase(request: event.request);
      response.when(
        success: (data) {
          if (data.result == 1) {
            final items = data.data ?? [];
            emit(
              state.copyWith(
                invoices: items,
                clearReturned: true,
                status: MoreActionsStatus.success,

                isFullReturn: false,
                clearErrorMessage: true,
                clearFetchError: true,
                clearFailedInvoiceId: true,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data.errorMessageAr,
                invoices: [],
                status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.invoices,
                isFullReturn: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.invoices,
              isFullReturn: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          invoices: const [],
          errorMessage: ErrorHandler.handle(e).apiErrorModel.errorMessageAr,
          status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.invoices,
          isFullReturn: false,
        ),
      );
    }
  }

  Future<void> _onFetchInvoicesAcredit(
    FetchAllInvoicesAcreditDataEvent event,
    Emitter<MoreActionsState> emit,
  ) async {
    emit(state.copyWith(clearFetchError: true, status: MoreActionsStatus.loading));

    try {
      final response = await getInvoiceAccreditingDataUseCase(
        request: event.request,
      );
      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                acreditData: data.data,
                clearReturned: true,
                status: MoreActionsStatus.success,
                isFullReturn: false,
                clearErrorMessage: true,
                clearFetchError: true,
                clearFailedInvoiceId: true,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data.errorMessageAr,
                invoices: [],
                status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.accreditingData,
                isFullReturn: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.accreditingData,
              isFullReturn: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          invoices: const [],
          errorMessage: ErrorHandler.handle(e).apiErrorModel.errorMessageAr,
          status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.accreditingData,
          isFullReturn: false,
        ),
      );
    }
  }

  FutureOr<void> _onAddCashTransactionForSession(
    AddCashTransactionForSessionEvent event,
    Emitter<MoreActionsState> emit,
  ) async {
    emit(state.copyWith(clearFetchError: true, status: MoreActionsStatus.loading));
    try {
      final response = await addCashTransactionForSessionUseCase(
        request: event.cashTransaction,
      );
      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                status: MoreActionsStatus.success,
                isFullReturn: false,
                clearErrorMessage: true,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data.errorMessageAr,
                status: MoreActionsStatus.failure,
                isFullReturn: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              status: MoreActionsStatus.failure,
              isFullReturn: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: ErrorHandler.handle(e).apiErrorModel.errorMessageAr,
          status: MoreActionsStatus.failure,
          isFullReturn: false,
        ),
      );
    }
  }

  FutureOr<void> _onFetchCashTransactionForSession(
    FetchCashTransactionForSessionEvent event,
    Emitter<MoreActionsState> emit,
  ) async {
    emit(state.copyWith(clearFetchError: true, status: MoreActionsStatus.loading));
    try {
      final response = await getCashTransactionForSessionUseCase(
        employeesId: event.employeeId,
      );
      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                transactionsResponse: data.data,
                status: MoreActionsStatus.success,
                clearErrorMessage: true,
                clearFetchError: true,
                clearFailedInvoiceId: true,
                isFullReturn: false,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data.errorMessageAr,
                status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.cashTransactions,
                isFullReturn: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.cashTransactions,
              isFullReturn: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: ErrorHandler.handle(e).apiErrorModel.errorMessageAr,
          status: MoreActionsStatus.failure,
              fetchError: MoreActionsFetchError.cashTransactions,
          isFullReturn: false,
        ),
      );
    }
  }

  FutureOr<void> _acreditPosInvoice(
    AccreditePOSInvoicesEvent event,
    Emitter<MoreActionsState> emit,
  ) async {
    emit(state.copyWith(clearFetchError: true, status: MoreActionsStatus.loading));
    try {
      final response = await accreditePOSInvoicesUseCase(
        request: event.request,
      );
      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                status: MoreActionsStatus.successAcredit,
                clearErrorMessage: true,
                isFullReturn: false,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data.errorMessageAr,
                status: MoreActionsStatus.failure,
                isFullReturn: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              status: MoreActionsStatus.failure,
              isFullReturn: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: ErrorHandler.handle(e).apiErrorModel.errorMessageAr,
          status: MoreActionsStatus.failure,
          isFullReturn: false,
        ),
      );
    }
  }
}
