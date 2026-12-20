// ignore_for_file: deprecated_member_use

import 'package:apex_restaurant/core/helpers/helper_methods.dart';
import 'package:apex_restaurant/core/shared/widgets/retry_state_view.dart';
import 'package:apex_restaurant/core/helpers/size_helper.dart';
import 'package:apex_restaurant/core/router/routes.dart';
import 'package:apex_restaurant/featchers/cart/data/models/cart_screen_args.dart';
import 'package:apex_restaurant/featchers/orders/domain/mapper/restored_invoice_mapper.dart';
import 'package:apex_restaurant/featchers/pos/presentation/bloc/pos_bloc.dart';
import 'package:apex_restaurant/featchers/pos/presentation/bloc/pos_event.dart';
import 'package:apex_restaurant/featchers/pos/presentation/pages/pos_page.dart';
import 'package:apex_restaurant/featchers/tables/presentation/bloc/tables_bloc.dart';
import 'package:apex_restaurant/featchers/tables/presentation/bloc/tables_event.dart';
import 'package:apex_restaurant/featchers/tables/presentation/bloc/tables_state.dart';
import 'package:apex_restaurant/featchers/tables/presentation/tablet_widgets/tablet_add_customer_sheet.dart';
import 'package:apex_restaurant/gen/assets.gen.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../pos/data/enums/table_status.dart';
import '../../domain/entities/table_entity.dart';
import '../widgets/add_reservation_bottom_sheet.dart';
import '../../../../generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TableCard extends StatefulWidget {
  const TableCard({super.key, required this.table, required this.inCartScreen});
  final TableEntity table;
  final bool inCartScreen;
  @override
  State<TableCard> createState() => _TableCardState();
}

class _TableCardState extends State<TableCard> {
  OverlayEntry? _overlayEntry;

  bool _isOpen = false;
  bool _waitingForRestore = false;

  void _openMenu(BuildContext context) {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    if (mounted) setState(() => _isOpen = true);
  }

  void _closeMenu() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) setState(() => _isOpen = false);
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    final parentContext = context;

    return OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            GestureDetector(
              onTap: _closeMenu,
              behavior: HitTestBehavior.translucent,
              child: const SizedBox.expand(),
            ),
            Positioned(
              left: offset.dx,
              top: offset.dy + size.height / 2,
              width: size.width,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BlocBuilder<TablesBloc, TablesState>(
                      builder: (context, state) {
                        return TextButton(
                          onPressed: () {
                            _closeMenu();
                            SizeHelper.isMobile
                                ? AddReservationBottomSheet.show(
                                    parentContext,
                                    selectedTable: widget.table,
                                  )
                                : TabletAddReservationBottomSheet.show(
                                    parentContext,
                                    state.tables,
                                    context.read<CartBloc>().state.persons,
                                    widget.table,
                                  );
                          },
                          child: Text(S.of(parentContext).addNewReservation),
                        );
                      },
                    ),

                    if (widget.table.bookingTableInvoiceId != null)
                      TextButton(
                        onPressed: () {
                          _closeMenu();
                          setState(() => _waitingForRestore = true);

                          context.read<CartBloc>().add(
                            SelectCartTableEvent(table: widget.table),
                          );
                          context.read<TablesBloc>().add(
                            RestoreOrderEvent(
                              invoiceId: widget.table.bookingTableInvoiceId!,
                              canEdite: widget.table.canEdit ?? true,
                            ),
                          );
                        },
                        child: Text(S.of(parentContext).openInvoice),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onTableStateChanged(BuildContext context, TablesState state) {
    setState(() => _waitingForRestore = false);
    final model = state.restoredInvoiceModel!;
    final canEdit = model.invoice?.canEdit ?? true;

    context.read<CartBloc>().add(
      SyncRestoredInvoiceEvent(
        model.toRestoredCartData(context),
        canEdit: canEdit,
        isPending: true,
      ),
    );
    context.read<TablesBloc>().add(const ClearRestoredInvoiceEvent());

    if (SizeHelper.isMobile) {
      context.pushReplacementNamed(
        Routes.cartScreen,
        extra: CartScreenArgs(isRestored: true, canEdite: canEdit),
      );
    } else {
      context.read<PosBloc>().add(
        SelectedNavIndexEvent(selectedNavIndex: PosBottomNavEnm.menu),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final iconSizes = context.iconSizes;
    final cartState = context.select((CartBloc b) => b.state);
    final lang = S.of(context);
    final isAvailable = widget.table.status == TableStatus.available;
    final isBusy = widget.table.bookingTableInvoiceId != null;
    return BlocListener<TablesBloc, TablesState>(
      listenWhen: (previous, current) =>
          _waitingForRestore &&
          (current.status == TablesStatus.success ||
              current.restoreErrorInvoiceId != previous.restoreErrorInvoiceId),
      listener: (context, state) {
        if (state.status == TablesStatus.success &&
            state.restoredInvoiceModel != null) {
          _onTableStateChanged(context, state);
        } else if (state.restoreErrorInvoiceId == widget.table.bookingTableInvoiceId) {
          setState(() => _waitingForRestore = false);
        }
      },

      child: GestureDetector(
        onTap: isAvailable
            ? () {
                if (widget.inCartScreen) {
                  if (!isBusy) {
                    context.read<CartBloc>().add(
                      SelectCartTableEvent(table: widget.table),
                    );
                    context.pop();
                    HelperMethods.showSnackBar(
                      context: context,
                      message: lang.tableForOrderChanged(
                        cartState.orderNumber ?? 0,
                      ),
                      isError: false,
                    );
                  }
                } else {
                  _isOpen ? _closeMenu() : _openMenu(context);
                }
              }
            : null,
        child: Container(
          padding: EdgeInsets.all(spacing.xxs),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface,
            borderRadius: BorderRadius.circular(spacing.radiusSm),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Stack(
            children: [
              if (context.select((TablesBloc bloc) => bloc.state.restoreErrorInvoiceId) == widget.table.bookingTableInvoiceId && widget.table.bookingTableInvoiceId != null)
                Positioned.fill(
                  child: Container(
                    color: theme.colorScheme.surface.withValues(alpha: 0.96),
                    padding: EdgeInsets.all(spacing.xs),
                    child: Center(
                      child: RetryStateView(
                        message: context.select((TablesBloc bloc) => bloc.state.restoreErrorMessage),
                        onRetry: () {
                          setState(() => _waitingForRestore = true);
                          context.read<TablesBloc>().add(RestoreOrderEvent(
                            invoiceId: widget.table.bookingTableInvoiceId!,
                            canEdite: widget.table.canEdit ?? true,
                          ));
                        },
                      ),
                    ),
                  ),
                ),
              if (_waitingForRestore)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(spacing.radiusSm),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    ),
                  ),
                ),
              Align(
                alignment: AlignmentGeometry.topLeft,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: isAvailable && !isBusy ? Colors.green : Colors.red,
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    height: SizeHelper.height! / 12,

                    child: isBusy
                        ? Assets.filledTable.image()
                        : Assets.emptyTable.image(),
                  ),
                  Text(
                    '${lang.table} ${widget.table.arabicName}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: iconSizes.xs,
                        color: theme.colorScheme.onPrimary,
                      ),
                      SizedBox(width: spacing.xxs),
                      Text(
                        '${widget.table.seatNumbers} ${lang.seats}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: spacing.sm,
                      vertical: spacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: isAvailable
                          ? context.appExtraTheme.greenBackground.withOpacity(
                              .1,
                            )
                          : theme.colorScheme.error.withOpacity(.1),
                      borderRadius: BorderRadius.circular(spacing.radiusLg),
                    ),
                    child: Text(
                      isBusy ? lang.reserved : lang.available,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isAvailable
                            ? context.appExtraTheme.greenBackground
                            : theme.colorScheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
