import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_bloc.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_event.dart';
import 'package:apex_restaurant/featchers/cart/data/models/get_client_request.dart';
import 'package:apex_restaurant/featchers/home/presentation/bloc/home_bloc.dart';
import 'package:apex_restaurant/featchers/tables/presentation/tablet_widgets/reservation_tablet_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/shared/widgets/retry_state_view.dart';
import '../../../../core/helpers/helper_methods.dart';
import '../../../cart/data/models/pos_client_model.dart';
import '../../data/models/get_floor_request.dart';
import '../../data/models/get_table_request.dart';
import '../../domain/entities/floor_entity.dart';
import '../bloc/tables_bloc.dart';
import '../bloc/tables_event.dart';
import '../bloc/tables_state.dart';
import '../widgets/floor_selector.dart';
import '../widgets/main_segmented_tab.dart';
import '../tablet_widgets/tables_grid.dart';

class TablesTabletScreen extends StatefulWidget {
  const TablesTabletScreen({
    super.key,
    required this.personList,
    required this.inCartScreen,
  });

  final List<PosClientModel> personList;
  final bool inCartScreen;

  @override
  State<TablesTabletScreen> createState() => _TablesTabletScreenState();
}

class _TablesTabletScreenState extends State<TablesTabletScreen> {
  int _selectedFloorIndex = 0;
  int _lastActiveTab = 0;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<TablesBloc>();
    final homestate = context.read<HomeBloc>().state;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      bloc.add(
        FetchFloorsEvent(
          GetFloorsRequest(
            pageNumber: 1,
            pageSize: 100,
            branchID:
                homestate.selectedEmployeeBranch?.branchId ??
                homestate.branches.first.branchId,
          ),
        ),
      );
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

  void _onFloorSelected(int index, List<FloorEntity> floors) {
    setState(() => _selectedFloorIndex = index);
    if (floors.isNotEmpty && index < floors.length) {
      final floor = floors[index];
      context.read<TablesBloc>().add(
        FetchTablesEvent(
          GetTablesRequest(
            pageNumber: 1,
            pageSize: 100,
            floorID: floor.id,
            forPOS: false,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;

    return BlocConsumer<TablesBloc, TablesState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage ||
          previous.activeTab != current.activeTab,
      listener: (context, state) {
        final tabChanged = _lastActiveTab != state.activeTab;
        _lastActiveTab = state.activeTab;
        if (tabChanged && state.activeTab == 0 && state.floors.isNotEmpty) {
          final floorIndex = _selectedFloorIndex.clamp(
            0,
            state.floors.length - 1,
          );
          final floor = state.floors[floorIndex];
          context.read<TablesBloc>().add(
            FetchTablesEvent(
              GetTablesRequest(
                pageNumber: 1,
                pageSize: 100,
                floorID: floor.id,
                forPOS: false,
              ),
            ),
          );
        }
        if (state.status == TablesStatus.failure &&
            state.errorMessage != null &&
            state.errorMessage!.isNotEmpty) {
          HelperMethods.showSnackBar(
            context: context,
            message: state.errorMessage!,
            isError: true,
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.status == TablesStatus.loading;

        return Scaffold(
          backgroundColor: theme.colorScheme.surface,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Main Tab Control Bar (Tables vs Reservations)
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(spacing.radiusLg),
                    ),
                    child: MainSegmentedTab(
                      activeTab: state.activeTab,
                      onTabChanged: (tab) => context.read<TablesBloc>().add(
                        SwitchMainTabEvent(tab),
                      ),
                    ),
                  ),
                  SizedBox(height: spacing.md),

                  // TAB 1: Tables Arrangement View
                  if (state.activeTab == 0) ...[
                    if (isLoading && state.floors.isEmpty)
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.status == TablesStatus.failure &&
                        state.floors.isEmpty)
                      Expanded(
                        child: RetryStateView(
                          message: state.errorMessage,
                          onRetry: () => context.read<TablesBloc>().add(
                            FetchFloorsEvent(
                              GetFloorsRequest(pageNumber: 1, pageSize: 100),
                            ),
                          ),
                        ),
                      )
                    else ...[
                      // Horizontal Floor Chips
                      SizedBox(
                        height: 44,
                        child: FloorSelector(
                          floors: state.floors,
                          selectedIndex: _selectedFloorIndex,
                          onFloorSelected: (index) =>
                              _onFloorSelected(index, state.floors),
                        ),
                      ),
                      SizedBox(height: spacing.lg),

                      // Grid Content Area
                      Expanded(
                        child: isLoading && state.tables.isEmpty
                            ? const Center(child: CircularProgressIndicator())
                            : state.status == TablesStatus.failure
                            ? RetryStateView(
                                message: state.errorMessage,
                                onRetry: () {
                                  if (state.floors.isEmpty ||
                                      _selectedFloorIndex >=
                                          state.floors.length) {
                                    context.read<TablesBloc>().add(
                                      FetchFloorsEvent(
                                        GetFloorsRequest(
                                          pageNumber: 1,
                                          pageSize: 100,
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  final floor =
                                      state.floors[_selectedFloorIndex];
                                  context.read<TablesBloc>().add(
                                    FetchTablesEvent(
                                      GetTablesRequest(
                                        pageNumber: 1,
                                        pageSize: 100,
                                        floorID: floor.id,
                                        forPOS: false,
                                      ),
                                    ),
                                  );
                                },
                              )
                            : state.tables.isEmpty
                            ? RetryStateView(
                                isEmpty: true,
                                onRetry: () {
                                  if (state.floors.isEmpty ||
                                      _selectedFloorIndex >=
                                          state.floors.length) {
                                    context.read<TablesBloc>().add(
                                      FetchFloorsEvent(
                                        GetFloorsRequest(
                                          pageNumber: 1,
                                          pageSize: 100,
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  final floor =
                                      state.floors[_selectedFloorIndex];
                                  context.read<TablesBloc>().add(
                                    FetchTablesEvent(
                                      GetTablesRequest(
                                        pageNumber: 1,
                                        pageSize: 100,
                                        floorID: floor.id,
                                        forPOS: false,
                                      ),
                                    ),
                                  );
                                },
                              )
                            : SingleChildScrollView(
                                child: TablesGrid(
                                  tables: state.tables,
                                  inCartScreen: widget.inCartScreen,
                                ),
                              ),
                      ),
                    ],
                  ]
                  // TAB 2: Reservations View
                  else ...[
                    Expanded(
                      child: ReservationsTabletView(
                        floors: state.floors,
                        personList: context.read<CartBloc>().state.persons,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
