import 'package:apex_restaurant/featchers/orders/data/model/pinding_invoice_model.dart';
import 'package:apex_restaurant/featchers/orders/data/model/restored_invoice_model.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/floor_entity.dart';
import '../../domain/entities/reservation_entity.dart';
import '../../domain/entities/table_entity.dart';
import 'package:equatable/equatable.dart';

enum TablesStatus {
  initial,
  loading,
  success,
  pindingSussess,
  reservationSuccess,
  failure,
}

class TablesState extends Equatable {
  final TablesStatus status;
  final int activeTab; // 0: Tables, 1: Reservations
  final List<TableEntity> tables;
  final TableEntity? selectedTable;
  final List<FloorEntity> floors;
  final FloorEntity? selectedFloor;
  final TextEditingController fromDateController;
  final TextEditingController toDateController;
  final List<ReservationEntity> reservations;
  final String? errorMessage;
  final List<PindingInvoiceModel>? pindingInvoices;
  final int? restoringInvoiceId;
  final int? restoreErrorInvoiceId;
  final String? restoreErrorMessage;
  final RestoredInvoiceModel? restoredInvoiceModel;
  final bool canEdit;
  TablesState({
    this.status = TablesStatus.initial,
    this.activeTab = 0,
    this.reservations = const [],
    this.errorMessage,
    this.tables = const [],
    this.floors = const [],
    this.pindingInvoices,
    this.restoringInvoiceId,
    this.restoreErrorInvoiceId,
    this.restoreErrorMessage,
    this.restoredInvoiceModel,
    this.canEdit = true,
    this.selectedTable,
    this.selectedFloor,
    TextEditingController? fromDateController,
    TextEditingController? toDateController,
  }) : fromDateController = fromDateController ?? TextEditingController(),
       toDateController = toDateController ?? TextEditingController();

  TablesState copyWith({
    TablesStatus? status,
    int? activeTab,
    List<TableEntity>? tables,
    TableEntity? selectedTable,
    List<FloorEntity>? floors,
    FloorEntity? selectedFloor,
    List<ReservationEntity>? reservations,
    List<PindingInvoiceModel>? pindingInvoices,
    String? errorMessage,
    int? restoringInvoiceId,
    int? restoreErrorInvoiceId,
    String? restoreErrorMessage,
    bool clearRestoreError = false,
    RestoredInvoiceModel? restoredInvoiceModel,
    TextEditingController? fromDateController,
    TextEditingController? toDateController,
    bool? canEdit,
    bool? clearRestoringId,
    bool clearSelection = false,
    bool clearTables = false,
    bool clearSelectedFloor = false,
  }) {
    return TablesState(
      status: status ?? this.status,
      activeTab: activeTab ?? this.activeTab,
      tables: clearTables ? [] : tables ?? this.tables,
      selectedTable: clearSelection
          ? null
          : selectedTable ?? this.selectedTable,
      selectedFloor: clearSelectedFloor
          ? null
          : selectedFloor ?? this.selectedFloor,
      floors: floors ?? this.floors,
      pindingInvoices: pindingInvoices ?? this.pindingInvoices,
      reservations: reservations ?? this.reservations,
      errorMessage: errorMessage,
      restoringInvoiceId: clearRestoringId == true
          ? null
          : restoringInvoiceId ?? this.restoringInvoiceId,
      restoreErrorInvoiceId: clearRestoreError
          ? null
          : restoreErrorInvoiceId ?? this.restoreErrorInvoiceId,
      restoreErrorMessage: clearRestoreError
          ? null
          : restoreErrorMessage ?? this.restoreErrorMessage,
      restoredInvoiceModel: clearRestoringId == true
          ? null
          : restoredInvoiceModel ?? this.restoredInvoiceModel,
      canEdit: canEdit ?? this.canEdit,
      fromDateController: fromDateController ?? this.fromDateController,
      toDateController: toDateController ?? this.toDateController,
    );
  }

  @override
  List<Object?> get props => [
    status,
    activeTab,
    tables,
    selectedTable,
    floors,
    selectedFloor,
    reservations,
    errorMessage,
    pindingInvoices,
    restoringInvoiceId,
    restoreErrorInvoiceId,
    restoreErrorMessage,
    restoredInvoiceModel,
    fromDateController,
    toDateController,
  ];
}
