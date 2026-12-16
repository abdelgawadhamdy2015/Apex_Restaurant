import 'package:apex_restaurant/featchers/more_actions/presentation/screens/responsibility_shared_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_extra_theme.dart';
import '../../../../generated/l10n.dart';
import '../../data/model/transactions_response.dart';
import '../bloc/more_actions_bloc.dart';
import '../bloc/more_actions_event.dart';
import '../bloc/more_actions_state.dart';

class CustodyLogTabletView extends StatefulWidget {
  final int employeeId;

  const CustodyLogTabletView({super.key, required this.employeeId});

  @override
  State<CustodyLogTabletView> createState() => _CustodyLogTabletViewState();
}

class _CustodyLogTabletViewState extends State<CustodyLogTabletView> {
  CustodyFilter _filter = CustodyFilter.all;
  final GlobalKey _printKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
  }

  void _fetchTransactions() {
    context.read<MoreActionsBloc>().add(
      FetchCashTransactionForSessionEvent(employeeId: widget.employeeId),
    );
  }

  List<TransactionItem> _getFilteredItems(List<TransactionItem> items) {
    switch (_filter) {
      case CustodyFilter.additions:
        return items.where((e) => (e.signal ?? 0) == -1).toList();
      case CustodyFilter.withdrawals:
        return items.where((e) => (e.signal ?? 0) != -1).toList();
      case CustodyFilter.all:
        return items;
    }
  }

  List<List<String>> _exportRows(S lang) {
    final items =
        context.read<MoreActionsBloc>().state.transactionsResponse?.items ?? [];
    return [
      [lang.date, lang.type, lang.amount, lang.additionalNotes, lang.user],
      ...items.map(
        (item) => [
          item.date?.toIso8601String() ?? '',
          (item.signal ?? 0) == -1 ? lang.addCustody : lang.withdrawCustody,
          (item.amount ?? 0).toStringAsFixed(2),
          item.notes ?? '',
          item.userAr ?? item.userEn ?? '',
        ],
      ),
    ];
  }

  String _csvCell(String value) => '"${value.replaceAll('"', '""')}"';

  Future<void> _exportCsv() async {
    final lang = S.of(context);
    final csv = _exportRows(
      lang,
    ).map((row) => row.map(_csvCell).join(',')).join('\r\n');
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(lang.savedSuccessfully)));
  }

  Future<void> _print() async {
    final renderObject = _printKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).noDataFound)));
      return;
    }
    final image = await renderObject.toImage(pixelRatio: 2);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) return;
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (_) => pw.Center(
          child: pw.Image(
            pw.MemoryImage(byteData.buffer.asUint8List()),
            fit: pw.BoxFit.contain,
          ),
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (_) => pdf.save());
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '--';
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(date.hour)}:${two(date.minute)} ${date.year}-${two(date.month)}-${two(date.day)}";
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final extraTheme = theme.extension<AppExtraTheme>();
    final spacing = context.spacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResponsibilityPageTabs(
          active: ResponsibilityTab.log,
          onTabChanged: (tab) {
            context.read<MoreActionsBloc>().add(
              ChangeActiveTabEvent(activeTab: tab),
            );
          },
        ),
        SizedBox(height: spacing.lg),
        BlocBuilder<MoreActionsBloc, MoreActionsState>(
          builder: (context, state) {
            final response = state.transactionsResponse;
            final items = response?.items ?? const <TransactionItem>[];
            final additions =
                response?.totalAdds ??
                items
                    .where((e) => (e.signal ?? 0) == -1)
                    .fold<double>(0.0, (sum, e) => sum + (e.amount ?? 0.0));
            final withdrawals =
                response?.totalRemoves ??
                items
                    .where((e) => (e.signal ?? 0) != -1)
                    .fold<double>(0.0, (sum, e) => sum + (e.amount ?? 0.0));
            return _BalanceSummaryCard(
              balance: response?.fund ?? (additions - withdrawals),
              totalAdditions: additions,
              totalWithdrawals: withdrawals,
            );
          },
        ),
        SizedBox(height: spacing.md),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _exportCsv,
              icon: Icon(
                Icons.download,
                size: context.iconSizes.sm,
                color: AppColors.white,
              ),
              label: Text(
                lang.exportCsv,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    extraTheme?.greenBackground ?? AppColors.success,
                padding: EdgeInsets.symmetric(
                  vertical: spacing.sm,
                  horizontal: spacing.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(spacing.radiusSm),
                ),
              ),
            ),
            SizedBox(width: spacing.sm),
            OutlinedButton.icon(
              onPressed: _print,
              icon: Icon(
                Icons.print_outlined,
                size: context.iconSizes.sm,
                color: colorScheme.primary,
              ),
              label: Text(
                lang.print,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colorScheme.primary),
                padding: EdgeInsets.symmetric(
                  vertical: spacing.sm,
                  horizontal: spacing.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(spacing.radiusSm),
                ),
              ),
            ),
            const Spacer(),
            ResponsibilityFilterChips(
              selected: _filter,
              onChanged: (f) => setState(() => _filter = f),
            ),
          ],
        ),
        SizedBox(height: spacing.lg),
        Expanded(
          child: BlocBuilder<MoreActionsBloc, MoreActionsState>(
            builder: (context, state) {
              if (state.status == MoreActionsStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == MoreActionsStatus.failure) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        state.message ?? S.of(context).somethingWentWrong,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                      SizedBox(height: spacing.md),
                      ElevatedButton(
                        onPressed: _fetchTransactions,
                        child: Text(S.of(context).retry),
                      ),
                    ],
                  ),
                );
              }

              final allItems = state.transactionsResponse?.items ?? [];
              final filteredList = _getFilteredItems(allItems);

              if (filteredList.isEmpty) {
                return Center(
                  child: Text(
                    S.of(context).noDataFound,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSecondary,
                    ),
                  ),
                );
              }

              return Container(
                decoration: BoxDecoration(
                  color: colorScheme.onSurface,
                  borderRadius: BorderRadius.circular(spacing.radiusMd),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  child: RepaintBoundary(
                    key: _printKey,
                    child: Table(
                      columnWidths: const {
                        0: FlexColumnWidth(1.3),
                        1: FlexColumnWidth(1.0),
                        2: FlexColumnWidth(1.0),
                        3: FlexColumnWidth(2.0),
                        4: FlexColumnWidth(1.2),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(color: colorScheme.surface),
                          children: [
                            _buildHeaderCell(context, lang.date),
                            _buildHeaderCell(context, lang.type),
                            _buildHeaderCell(context, lang.amount),
                            _buildHeaderCell(context, lang.additionalNotes),
                            _buildHeaderCell(context, lang.user),
                          ],
                        ),
                        for (final entry in filteredList)
                          TableRow(
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: colorScheme.outlineVariant,
                                ),
                              ),
                            ),
                            children: [
                              _buildDataCell(context, _formatDate(entry.date)),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: spacing.sm,
                                  horizontal: spacing.sm,
                                ),
                                child: CustodyTypeBadge(
                                  isAddition: (entry.signal ?? 0) == -1,
                                ),
                              ),
                              _buildDataCell(
                                context,
                                (entry.amount ?? 0.0).toStringAsFixed(2),
                                color: (entry.signal ?? 0) == -1
                                    ? (extraTheme?.greenBackground ??
                                          AppColors.success)
                                    : colorScheme.error,
                                bold: true,
                              ),
                              _buildDataCell(context, entry.notes ?? '--'),
                              _buildDataCell(
                                context,
                                entry.userAr ?? entry.userEn ?? '--',
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderCell(BuildContext context, String label) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: spacing.sm,
        horizontal: spacing.sm,
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSecondary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDataCell(
    BuildContext context,
    String text, {
    Color? color,
    bool bold = false,
  }) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: spacing.sm,
        horizontal: spacing.sm,
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: color ?? theme.colorScheme.onSecondary,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

class _BalanceSummaryCard extends StatelessWidget {
  const _BalanceSummaryCard({
    required this.balance,
    required this.totalAdditions,
    required this.totalWithdrawals,
  });

  final double balance;
  final double totalAdditions;
  final double totalWithdrawals;

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final colorScheme = theme.colorScheme;
    return Container(
      padding: EdgeInsets.all(spacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(lang.currentBalance, style: theme.textTheme.bodyMedium),
          Text(
            lang.priceWithCurrency(balance.toStringAsFixed(2)),
            style: theme.textTheme.titleLarge?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${lang.totalAdditions}: ${totalAdditions.toStringAsFixed(2)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color:
                        theme.extension<AppExtraTheme>()?.greenBackground ??
                        AppColors.success,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '${lang.totalWithdrawals}: ${totalWithdrawals.toStringAsFixed(2)}',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
