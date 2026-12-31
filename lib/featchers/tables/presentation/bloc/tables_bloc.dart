// presentation/bloc/tables_bloc.dart

import 'dart:developer';

import 'package:apex_restaurant/core/service/api_result.dart';
import 'package:apex_restaurant/featchers/orders/domain/usescase/orders_usescase.dart';
import 'package:apex_restaurant/featchers/tables/data/models/get_table_request.dart';
import 'package:apex_restaurant/featchers/tables/domain/entities/reservation_entity.dart';
import 'package:apex_restaurant/featchers/tables/domain/usescase/tables_usecase.dart';
import 'package:apex_restaurant/featchers/tables/presentation/bloc/tables_event.dart';
import 'package:apex_restaurant/featchers/tables/presentation/bloc/tables_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TablesBloc extends Bloc<TablesEvent, TablesState> {
  final GetReservationsUseCase getReservationsUseCase;
  final CreateReservationUseCase createReservationUseCase;
  final EditReservationUseCase editReservationUseCase;
  final CancelReservationUseCase cancelReservationUseCase;
  final GetFloorsUseCase getFloorsUseCase;
  final GetTablesUseCase getTablesUseCase;
  final GetPindingTableInvoiceUseCase getPindingTableInvoiceUseCase;
  final GetPosInvoiceDataByIdUseCase restoreHeldOrderUseCase;

  TablesBloc({
    required this.getReservationsUseCase,
    required this.createReservationUseCase,
    required this.editReservationUseCase,
    required this.cancelReservationUseCase,
    required this.getFloorsUseCase,
    required this.getTablesUseCase,
    required this.getPindingTableInvoiceUseCase,
    required this.restoreHeldOrderUseCase,
  }) : super(TablesState()) {
    on<FetchReservationsEvent>(_onFetchReservations);
    on<SwitchMainTabEvent>(_onSwitchMainTab);
    on<AddReservationEvent>(_onAddReservation);
    on<EditReservationEvent>(_onEditReservation);
    on<CancelReservationEvent>(_onCancelReservation);
    on<FetchFloorsEvent>(_onFetchFloors);
    on<FetchTablesEvent>(_onFetchTables);
    on<SelectFloorEvent>((event, emit) {
      emit(
        state.copyWith(
          selectedFloor: event.floorEntity,
          clearSelection: true,
          clearTables: true,
          clearSelectedFloor: event.floorEntity == null,
          status: TablesStatus.success,
        ),
      );
    });
    on<SelectTableEvent>(
      (event, emit) => emit(
        state.copyWith(
          selectedTable: event.tableEntity,
          clearSelection: event.clearSelection,
        ),
      ),
    );

    on<FetchRestaurantPosBookingTableEvent>(_onRestaurantPosBookingTable);
    on<RestoreOrderEvent>(_onRestoreOrder);
    on<ClearRestoredInvoiceEvent>((event, emit) {
      emit(
        state.copyWith(
          status: TablesStatus.initial,
          restoredInvoiceModel: null,
          clearRestoringId: true,
        ),
      );
    });
  }

  Future<void> _handleApiCall<T>({
    required Emitter<TablesState> emit,
    required Future<ApiResult<T>> Function() call,
    required bool Function(T data) isSuccessful,
    required void Function(T data) onSuccess,
    required String? Function(T data) errorMessage,
    bool? isCancel = false,
    bool emitLoading = false,
  }) async {
    if (emitLoading) {
      emit(state.copyWith(status: TablesStatus.loading));
    }
    try {
      final response = await call();
      response.when(
        success: (data) {
          if (isSuccessful(data)) {
            onSuccess(data);
          } else {
            emit(
              state.copyWith(
                status: TablesStatus.failure,
                errorMessage: errorMessage(data),
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              status: TablesStatus.failure,
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TablesStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onRestaurantPosBookingTable(
    FetchRestaurantPosBookingTableEvent event,
    Emitter<TablesState> emit,
  ) async {
    emit(state.copyWith(status: TablesStatus.loading));
    try {
      final response = await getPindingTableInvoiceUseCase(
        request: event.request,
      );
      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                pindingInvoices: data.data,
                status: TablesStatus.pindingSussess,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data.errorMessageAr,
                status: TablesStatus.failure,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              status: TablesStatus.failure,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          pindingInvoices: [],
          status: TablesStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onRestoreOrder(
    RestoreOrderEvent event,
    Emitter<TablesState> emit,
  ) async {
    emit(
      state.copyWith(
        restoringInvoiceId: event.invoiceId,
        clearRestoreError: true,
      ),
    );

    try {
      final response = await restoreHeldOrderUseCase(event.invoiceId, false);
      response.when(
        success: (data) {
          if (data.result == 1 && data.data != null) {
            emit(
              state.copyWith(
                status: TablesStatus.success,
                restoredInvoiceModel: data.data,
                clearRestoringId: false,
                clearRestoreError: true,
                canEdit: event.canEdite,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: TablesStatus.failure,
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
              status: TablesStatus.failure,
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
          status: TablesStatus.failure,
          errorMessage: 'حدث خطأ غير متوقع أثناء استرجاع الفاتورة',
          restoreErrorInvoiceId: event.invoiceId,
          restoreErrorMessage: 'حدث خطأ غير متوقع أثناء استرجاع الفاتورة',
          clearRestoringId: true,
        ),
      );
    }

    //add(FetchPindingInvoicesEvent(request: state.pindingInvoicesFilter));
  }

  Future<void> _onFetchReservations(
    FetchReservationsEvent event,
    Emitter<TablesState> emit,
  ) {
    return _handleApiCall(
      emit: emit,
      emitLoading: true,
      call: () => getReservationsUseCase(event.request),
      isSuccessful: (data) => data.result == 1,
      errorMessage: (data) => data.errorMessageAr,
      onSuccess: (data) => emit(
        state.copyWith(
          status: TablesStatus.success,
          reservations: data.data?.data,
        ),
      ),
    );
  }

  void _onSwitchMainTab(SwitchMainTabEvent event, Emitter<TablesState> emit) {
    emit(state.copyWith(activeTab: event.tabIndex));
  }

  Future<void> _onAddReservation(
    AddReservationEvent event,
    Emitter<TablesState> emit,
  ) {
    return _handleApiCall(
      emit: emit,
      emitLoading: true,
      call: () => createReservationUseCase(event.reservation),
      isSuccessful: (data) => data.result == 1,
      errorMessage: (data) => data.errorMessageAr,
      onSuccess: (_) =>
          emit(state.copyWith(status: TablesStatus.reservationSuccess)),
    );
  }

  Future<void> _onEditReservation(
    EditReservationEvent event,
    Emitter<TablesState> emit,
  ) {
    return _handleApiCall(
      emit: emit,
      emitLoading: true,
      call: () => editReservationUseCase(event.reservation),
      isSuccessful: (data) => data.result == 1,
      errorMessage: (data) => data.errorMessageAr,
      onSuccess: (_) {
        final updatedReservations = state.reservations.map((r) {
          if (r.id == event.reservation.reservationId) {
            return r.copyWith(
              id: event.reservation.reservationId,
              seatsCount: event.reservation.seatsCount,
              tableId: event.reservation.foodTablesId,
              dateTime: event.reservation.reservationDate != null
                  ? DateTime.parse(event.reservation.reservationDate!)
                  : r.dateTime,
              durationMinutes: event.reservation.reservationPeriod,
              notes: event.reservation.notes,
            );
          }

          return r;
        }).toList();

        emit(
          state.copyWith(
            status: TablesStatus.reservationSuccess,
            reservations: updatedReservations,
          ),
        );
      },
    );
  }

  Future<void> _onCancelReservation(
    CancelReservationEvent event,
    Emitter<TablesState> emit,
  ) {
    return _handleApiCall(
      isCancel: true,
      emitLoading: true,
      emit: emit,
      call: () => cancelReservationUseCase(event.id),
      isSuccessful: (data) => data.result == 1,
      errorMessage: (data) => data.errorMessageAr,
      onSuccess: (_) {
        final updatedReservations = state.reservations.map((reservation) {
          if (reservation.id == event.id) {
            return reservation.copyWith(status: ReservationStatus.cancelled);
          }
          return reservation;
        }).toList();
        emit(
          state.copyWith(
            status: TablesStatus.reservationSuccess,
            reservations: updatedReservations,
          ),
        );
      },
    );
  }

  Future<void> _onFetchFloors(
    FetchFloorsEvent event,
    Emitter<TablesState> emit,
  ) {
    log(event.request.toJson().toString());
    return _handleApiCall(
      emit: emit,
      emitLoading: true,
      call: () => getFloorsUseCase(request: event.request),
      isSuccessful: (data) => data.result == 1,
      errorMessage: (data) => data.errorMessageAr,
      onSuccess: (data) {
        final floorsList = data.data ?? [];
        emit(state.copyWith(status: TablesStatus.success, floors: floorsList));
        if (floorsList.isNotEmpty) {
          add(
            FetchTablesEvent(
              GetTablesRequest(
                pageNumber: 1,
                pageSize: 100,
                floorID: floorsList.first.id,
                forPOS: false,
              ),
            ),
          );
        }
      },
    );
  }

  Future<void> _onFetchTables(
    FetchTablesEvent event,
    Emitter<TablesState> emit,
  ) {
    return _handleApiCall(
      emit: emit,
      emitLoading: true,
      call: () => getTablesUseCase(request: event.request),
      isSuccessful: (data) => data.result == 1,
      errorMessage: (data) => data.errorMessageAr,
      onSuccess: (data) {
        final tablesList = data.data ?? [];
        emit(
          state.copyWith(
            status: TablesStatus.success,
            tables: tablesList,
            clearSelection: true,
          ),
        );
      },
    );
  }
}
