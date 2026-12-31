import 'package:apex_restaurant/core/helpers/helper_methods.dart';
import 'package:apex_restaurant/core/themes/app_extra_theme.dart';
import 'package:apex_restaurant/featchers/more_actions/data/model/add_cash_transaction_request.dart';
import 'package:apex_restaurant/featchers/more_actions/presentation/widgets/custody_log_tablet_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/helpers/size_helper.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/widgets/custom_app_bar.dart';
import '../../../../core/shared/widgets/retry_state_view.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../generated/l10n.dart';
import '../bloc/more_actions_bloc.dart';
import '../bloc/more_actions_event.dart';
import '../bloc/more_actions_state.dart';
import 'responsibility_shared_widgets.dart';

class CashierCustodyScreen extends StatefulWidget {
  final int employeeId;

  const CashierCustodyScreen({super.key, required this.employeeId});

  @override
  State<CashierCustodyScreen> createState() => _CashierCustodyScreenState();
}

class _CashierCustodyScreenState extends State<CashierCustodyScreen> {
  int _selectedTypeIndex = 0; // 0: Add Custody, 1: Withdraw Custody
  bool _isSubmittingTransaction = false;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MoreActionsBloc>().add(
        FetchCashTransactionForSessionEvent(employeeId: widget.employeeId),
      );
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _fetchTransactions() {
    context.read<MoreActionsBloc>().add(
      FetchCashTransactionForSessionEvent(employeeId: widget.employeeId),
    );
  }

  void _onConfirm() {
    final amountText = _amountController.text.trim();
    final notesText = _notesController.text.trim();

    if (amountText.isEmpty || double.tryParse(amountText) == null) {
      HelperMethods.showSnackBar(
        context: context,
        message: S.of(context).invalidAmount,
        isError: true,
      );
      return;
    }

    final amount = double.parse(amountText);
    final isAdd = _selectedTypeIndex == 0;

    _isSubmittingTransaction = true;
    context.read<MoreActionsBloc>().add(
      AddCashTransactionForSessionEvent(
        cashTransaction: AddCashTransactionRequest(
          employeesId: widget.employeeId,
          cashAmount: amount,
          notes: notesText,
          signal: isAdd ? -1 : 1, // -1 for Add, 1 for Withdraw
        ),
      ),
    );
  }

  void _openFullLog() {
    if (SizeHelper.isMobile) {
      context.pushNamed(Routes.custodyLogScreen, extra: widget.employeeId);
    } else {
      context.read<MoreActionsBloc>().add(
        const ChangeActiveTabEvent(activeTab: ResponsibilityTab.log),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<MoreActionsBloc, MoreActionsState>(
      builder: (context, state) {
        return !SizeHelper.isMobile
            ? _buildWideLayout(context, state)
            : Scaffold(
                backgroundColor: colorScheme.surface,
                appBar: CustomAppBar(
                  title: lang.cashierCustody,
                  showBackButton: true,
                  onBackPressed: () => Navigator.of(context).pop(),
                ),
                body: _buildMobileLayout(context),
              );
      },
    );
  }

  // ---------------------------------------------------------------------
  // Mobile Layout
  // ---------------------------------------------------------------------
  Widget _buildMobileLayout(BuildContext context) {
    final spacing = context.spacing;
    final lang = S.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RecentTransactionsCard(
            onViewFullLog: _openFullLog,
            onRetry: _fetchTransactions,
          ),
          SizedBox(height: spacing.lg),
          _CustodyTypeToggle(
            selectedIndex: _selectedTypeIndex,
            onChanged: (i) => setState(() => _selectedTypeIndex = i),
          ),
          SizedBox(height: spacing.lg),
          _buildFormFields(context),
          SizedBox(height: spacing.lg),
          BlocConsumer<MoreActionsBloc, MoreActionsState>(
            listener: (context, state) {
              if (_isSubmittingTransaction &&
                  state.status == MoreActionsStatus.failure) {
                _isSubmittingTransaction = false;
                HelperMethods.showSnackBar(
                  context: context,
                  message: state.message ?? lang.somethingWentWrong,
                  isError: true,
                );
              }

              if (_isSubmittingTransaction &&
                  state.status == MoreActionsStatus.success) {
                _isSubmittingTransaction = false;
                _amountController.clear();
                _notesController.clear();

                context.read<MoreActionsBloc>().add(
                  FetchCashTransactionForSessionEvent(
                    employeeId: widget.employeeId,
                  ),
                );
                HelperMethods.showSnackBar(
                  context: context,
                  message: lang.transactionAddedSuccessfully,
                  isError: false,
                );
              }
            },
            builder: (context, state) {
              if (state.status == MoreActionsStatus.loading) {
                return Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              }

              return _ActionButtons(
                onConfirm: _onConfirm,
                onCancel: () => context.pop(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Tablet/Wide Layout
  // ---------------------------------------------------------------------
  Widget _buildWideLayout(BuildContext context, MoreActionsState state) {
    final spacing = context.spacing;
    final activeTab = state.activeTab ?? ResponsibilityTab.custody;

    return Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: Column(
        children: [
          if (activeTab == ResponsibilityTab.custody) ...[
            ResponsibilityPageTabs(
              active: activeTab,
              onTabChanged: (tab) {
                context.read<MoreActionsBloc>().add(
                  ChangeActiveTabEvent(activeTab: tab),
                );
              },
            ),
            SizedBox(height: spacing.lg),
            Expanded(
              child: SingleChildScrollView(
                child: _buildCashierCustodyFormTablet(context),
              ),
            ),
          ] else ...[
            Expanded(
              child: CustodyLogTabletView(employeeId: widget.employeeId),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCashierCustodyFormTablet(BuildContext context) {
    final spacing = context.spacing;
    final lang = S.of(context);

    return BlocConsumer<MoreActionsBloc, MoreActionsState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (_isSubmittingTransaction &&
            state.status == MoreActionsStatus.success) {
          _isSubmittingTransaction = false;
          _amountController.clear();
          _notesController.clear();
          context.read<MoreActionsBloc>().add(
            FetchCashTransactionForSessionEvent(employeeId: widget.employeeId),
          );
          HelperMethods.showSnackBar(
            context: context,
            message: lang.transactionAddedSuccessfully,
            isError: false,
          );
        } else if (_isSubmittingTransaction &&
            state.status == MoreActionsStatus.failure) {
          _isSubmittingTransaction = false;
          HelperMethods.showSnackBar(
            context: context,
            message: state.message ?? lang.somethingWentWrong,
            isError: true,
          );
        }
      },
      builder: (context, state) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CustodyTypeToggle(
                  selectedIndex: _selectedTypeIndex,
                  onChanged: (i) => setState(() => _selectedTypeIndex = i),
                ),
                SizedBox(height: spacing.lg),
                _buildFormFields(context),
                SizedBox(height: spacing.lg),
                if (state.status == MoreActionsStatus.loading)
                  const Center(child: CircularProgressIndicator())
                else
                  _ActionButtons(
                    onConfirm: _onConfirm,
                    onCancel: () => setState(() {
                      _amountController.clear();
                      _notesController.clear();
                    }),
                  ),
              ],
            ),
          ),
          SizedBox(width: spacing.lg),
          Expanded(
            flex: 2,
            child: _RecentTransactionsCard(
              onViewFullLog: _openFullLog,
              onRetry: _fetchTransactions,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields(BuildContext context) {
    final lang = S.of(context);
    final spacing = context.spacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(lang.amount),
        SizedBox(height: spacing.xs),
        _AmountField(controller: _amountController),
        SizedBox(height: spacing.md),
        _SectionTitle(lang.additionalNotes),
        SizedBox(height: spacing.xs),
        _NotesField(controller: _notesController),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _CustodyTypeToggle extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _CustodyTypeToggle({
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;

    return Container(
      padding: EdgeInsets.all(spacing.xs),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentTab(
              title: lang.addCustody,
              icon: Icons.add_circle_outline,
              isSelected: selectedIndex == 0,
              onTap: () => onChanged(0),
            ),
          ),
          SizedBox(width: spacing.xs),
          Expanded(
            child: _SegmentTab(
              title: lang.withdrawCustody,
              icon: Icons.remove_circle_outline,
              isSelected: selectedIndex == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: spacing.sm),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(spacing.radiusSm),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: context.iconSizes.sm,
              color: isSelected ? AppColors.white : colorScheme.onSecondary,
            ),
            SizedBox(width: spacing.xs),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.white : colorScheme.onSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  final TextEditingController controller;
  const _AmountField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;

    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        hintText: "0.00",
        prefixIcon: Container(
          margin: EdgeInsets.all(spacing.xs),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.sm,
            vertical: spacing.xs,
          ),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(spacing.radiusSm),
          ),
          child: Text(
            lang.currencySarShort,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}

class _NotesField extends StatelessWidget {
  final TextEditingController controller;
  const _NotesField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return TextField(
      controller: controller,
      maxLines: 3,
      decoration: InputDecoration(
        hintText: lang.writeOperationDetailsHint,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSecondary,
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const _ActionButtons({required this.onConfirm, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: onConfirm,
            icon: Icon(Icons.check_circle_outline, color: AppColors.white),
            label: Text(
              lang.confirmTransaction,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              padding: EdgeInsets.symmetric(vertical: spacing.md),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(spacing.radiusSm),
              ),
            ),
          ),
        ),
        SizedBox(width: spacing.md),
        Expanded(
          flex: 1,
          child: OutlinedButton(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.onSurface,
              foregroundColor: AppColors.white,
              padding: EdgeInsets.symmetric(vertical: spacing.md),
              side: BorderSide(color: colorScheme.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(spacing.radiusSm),
              ),
            ),
            child: Text(
              lang.cancel,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentTransactionsCard extends StatelessWidget {
  final VoidCallback onViewFullLog;
  final VoidCallback onRetry;

  const _RecentTransactionsCard({
    required this.onViewFullLog,
    required this.onRetry,
  });

  String _getTimeAgo(DateTime? date, S lang) {
    if (date == null) {
      return '-';
    }

    final difference = DateTime.now().difference(date);

    // Future date protection
    if (difference.isNegative) {
      return lang.justNow;
    }

    if (difference.inDays > 0) {
      return lang.daysAgo(difference.inDays);
    }

    if (difference.inHours > 0) {
      return lang.hoursAgo(difference.inHours);
    }

    if (difference.inMinutes > 0) {
      return lang.minutesAgo(difference.inMinutes);
    }

    return lang.justNow;
  }

  DateTime? _getLastTransactionTime(MoreActionsState state, int signal) {
    final transactions = state.transactionsResponse?.items ?? [];

    final dates = transactions
        .where((t) => t.signal == signal && t.date != null)
        .map((t) => t.date!)
        .toList();

    if (dates.isEmpty) {
      return null;
    }

    return dates.reduce((a, b) => a.isAfter(b) ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final extra = theme.extension<AppExtraTheme>();
    final spacing = context.spacing;

    final state = context.watch<MoreActionsBloc>().state;

    final lastAddTime = _getLastTransactionTime(state, -1);
    final lastRemoveTime = _getLastTransactionTime(state, 1);

    if (state.transactionsResponse == null &&
        state.fetchError == MoreActionsFetchError.cashTransactions) {
      return RetryStateView(message: state.message, onRetry: onRetry);
    }

    return Container(
      padding: EdgeInsets.all(spacing.md),
      decoration: BoxDecoration(
        color: colorScheme.onSurface,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lang.recentTransactionsSummary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: spacing.md),

          _TransactionTile(
            title: lang.addBalance,
            subtitle: _getTimeAgo(lastAddTime, lang),
            amount: (state.transactionsResponse?.totalAdds ?? 0)
                .toStringAsFixed(2),
            isPositive: true,
            accentColor: extra?.greenBackground ?? AppColors.success,
            accentBg: AppColors.successLightTranslucent,
            icon: Icons.check,
          ),

          Divider(height: spacing.lg, color: colorScheme.outlineVariant),

          _TransactionTile(
            title: lang.withdrawExpenses,
            subtitle: _getTimeAgo(lastRemoveTime, lang),
            amount: (state.transactionsResponse?.totalRemoves ?? 0)
                .toStringAsFixed(2),
            isPositive: false,
            accentColor: colorScheme.error,
            accentBg: colorScheme.error.withValues(alpha: 0.08),
            icon: Icons.north_east,
          ),

          SizedBox(height: spacing.md),

          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onViewFullLog,
              style: TextButton.styleFrom(
                backgroundColor: colorScheme.primary.withValues(alpha: 0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(spacing.radiusSm),
                ),
              ),
              child: Text(
                lang.viewFullCustodyLog,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final bool isPositive;
  final Color accentColor;
  final Color accentBg;
  final IconData icon;

  const _TransactionTile({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPositive,
    required this.accentColor,
    required this.accentBg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;

    return Row(
      children: [
        Text(
          amount,
          style: theme.textTheme.titleMedium?.copyWith(
            color: accentColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              title,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSecondary,
              ),
            ),
          ],
        ),
        SizedBox(width: spacing.sm),
        Container(
          padding: EdgeInsets.all(spacing.xs),
          decoration: BoxDecoration(
            color: accentBg,
            borderRadius: BorderRadius.circular(spacing.radiusSm),
          ),
          child: Icon(icon, color: accentColor, size: context.iconSizes.sm),
        ),
      ],
    );
  }
}
