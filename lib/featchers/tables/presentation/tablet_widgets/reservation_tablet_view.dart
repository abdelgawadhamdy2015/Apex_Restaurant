import 'package:apex_restaurant/featchers/tables/domain/entities/floor_entity.dart';
import 'package:apex_restaurant/featchers/cart/data/models/get_client_request.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_bloc.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_event.dart';
import 'package:apex_restaurant/featchers/tables/domain/entities/reservation_entity.dart';
import 'package:apex_restaurant/featchers/tables/data/models/get_reservations_request.dart';
import 'package:apex_restaurant/featchers/tables/presentation/tablet_widgets/tablet_add_reservation.dart';
import 'package:apex_restaurant/featchers/tables/presentation/tablet_widgets/tablet_reservation_list.dart';
import 'package:apex_restaurant/featchers/tables/presentation/tablet_widgets/tablet_reservation_search_filter.dart';
import 'package:apex_restaurant/featchers/tables/presentation/tablet_widgets/tablet_reservation_status_filter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/shared/widgets/retry_state_view.dart';
import '../../../../generated/l10n.dart';
import '../../../cart/data/models/pos_client_model.dart';
import '../bloc/tables_bloc.dart';
import '../bloc/tables_event.dart';
import '../bloc/tables_state.dart';

class ReservationsTabletView extends StatefulWidget {
  const ReservationsTabletView({
    super.key,
    required this.floors,
    required this.personList,
  });

  final List<FloorEntity> floors;
  final List<PosClientModel> personList;

  @override
  State<ReservationsTabletView> createState() => _ReservationsTabletViewState();
}

class _ReservationsTabletViewState extends State<ReservationsTabletView> {
  int _selectedStatusIndex = 0;
  bool _searchFilterOpen = true;
  GetReservationRequest _lastRequest = const GetReservationRequest(
    pageNumber: 1,
    pageSize: 20,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.read<CartBloc>().state.persons.isEmpty) {
        context.read<CartBloc>().add(
          LoadPersonsData(
            request: GetClientsRequest(
              pageNumber: 1,
              pageSize: 1000,
              isSupplier: false,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final l10n = S.of(context);

    return BlocBuilder<TablesBloc, TablesState>(
      builder: (context, state) {
        final filteredReservations = _filterByStatus(
          state.reservations,
          _selectedStatusIndex,
        );

        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Add Reservation Yellow Button
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      TabletAddReservationDialog.show(
                        context,
                        state.tables,
                        widget.personList,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEAB308),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(spacing.radiusMd),
                      ),
                      elevation: 0,
                      padding: EdgeInsets.symmetric(horizontal: spacing.md),
                    ),
                    child: Text(
                      l10n.addNewReservation,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: spacing.sm),

                // Toggle button: show/hide the search filter card
                SizedBox(
                  height: 48,
                  width: 48,
                  child: Tooltip(
                    message: _searchFilterOpen
                        ? 'Hide filters'
                        : 'Show filters',
                    child: OutlinedButton(
                      onPressed: () => setState(
                        () => _searchFilterOpen = !_searchFilterOpen,
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: _searchFilterOpen
                            ? theme.colorScheme.primary.withValues(alpha: .1)
                            : null,
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(spacing.radiusMd),
                        ),
                      ),
                      child: Icon(
                        _searchFilterOpen
                            ? Icons.filter_alt_outlined
                            : Icons.filter_alt_off_outlined,
                        color: _searchFilterOpen
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: spacing.md),

                // Filter Fields (Floor, Customer, Date Range, Search) —
                // only takes up space in the row when open.
                if (_searchFilterOpen)
                  Expanded(
                    child: TabletReservationSearchFilterCard(
                      floors: widget.floors,
                      clients: widget.personList,
                      onSearch: (request) {
                        _lastRequest = request;
                        context.read<TablesBloc>().add(
                          FetchReservationsEvent(request),
                        );
                      },
                    ),
                  ),
              ],
            ),
            SizedBox(height: spacing.md),

            // Filter Chips (All, Pending, Confirmed, Cancelled/Passed)
            TabletReservationStatusFilters(
              selectedIndex: _selectedStatusIndex,
              reservations: state.reservations,
              onFilterChanged: (index) {
                setState(() => _selectedStatusIndex = index);
              },
            ),
            SizedBox(height: spacing.md),

            // Reservations Data Table Container
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(spacing.radiusLg),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: state.status == TablesStatus.loading
                    ? const Center(child: CircularProgressIndicator())
                    : state.status == TablesStatus.failure
                    ? RetryStateView(
                        message: state.errorMessage,
                        onRetry: () => context.read<TablesBloc>().add(
                          FetchReservationsEvent(_lastRequest),
                        ),
                      )
                    : filteredReservations.isEmpty
                    ? RetryStateView(
                        isEmpty: true,
                        onRetry: () => context.read<TablesBloc>().add(
                          FetchReservationsEvent(_lastRequest),
                        ),
                      )
                    : TabletReservationCardsList(
                        reservations: filteredReservations,
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<ReservationEntity> _filterByStatus(
    List<ReservationEntity> reservations,
    int filterIndex,
  ) {
    if (filterIndex == 0) return reservations;
    // Map index according to your status enum definitions:
    // 1: Pending (في الانتظار)
    // 2: Confirmed (مؤكد)
    // 3: Passed/Cancelled (ملغي)
    return reservations.where((res) {
      if (filterIndex == 1) return res.status == ReservationStatus.pending;
      if (filterIndex == 2) return res.status == ReservationStatus.confirmed;
      if (filterIndex == 3) return res.status == ReservationStatus.cancelled;
      return true;
    }).toList();
  }
}
