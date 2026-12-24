import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_event.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_state.dart';

import '../../../../../core/helpers/extensions.dart';
import '../../../../../core/themes/app_colors.dart';
import '../../../data/enums/cart_enum.dart';
import '../../bloc/cart_bloc.dart';
import '../../../../../generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shows subtotal, discount, delivery fee (when applicable), VAT and
/// the grand total for the current cart.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<CartBloc>().state;
    final spacing = context.spacing;
    final lang = S.of(context);
    final showDeliveryFee =
        state.selectedOrderType == CartOrderType.DELIVERY ||
        state.selectedOrderType == CartOrderType.DELIVERY_COMPANY;
    final dineInFee = state.selectedOrderType == CartOrderType.DINE_IN;
    final tobacoActive = state.tobaccoTaxAmount > 0;

    return Container(
      padding: EdgeInsets.all(spacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface,
        borderRadius: BorderRadius.circular(spacing.radiusLg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 2,
            child: state.isCalculating ? const LinearProgressIndicator() : null,
          ),
          SizedBox(height: spacing.xs),
          _SummaryRow(
            title: lang.subtotal,
            value:
                '${state.calculationResult?.subTotal.toStringAsFixed(2) ?? 0} ${lang.currencySarShort}',
          ),
          SizedBox(height: spacing.xs),
          _SummaryRow(
            title: lang.discountCoupon,
            value: lang.discountApplied(
              state.calculationResult != null
                  ? state.calculationResult!.invoiceDiscount.toStringAsFixed(2)
                  : 0,
            ),
            isSuccess: true,
          ),
          // if ((state.calculationResult?.totalItemDiscount ?? 0) > 0) ...[
          //   SizedBox(height: spacing.xs),
          //   _SummaryRow(
          //     title: 'خصم الأصناف',
          //     value: lang.discountApplied(
          //       state.calculationResult!.totalItemDiscount.toStringAsFixed(2),
          //     ),
          //     isSuccess: true,
          //   ),
          // ],
          if (showDeliveryFee) ...[
            SizedBox(height: spacing.xs),
            _SummaryRow(
              title: lang.deliveryFee,
              value:
                  '${state.deliveryCost.toStringAsFixed(2)} ${lang.currencySarShort}',
              canEitDeliveryCost: state.canEitDeliveryCost,
            ),
          ],
          if (dineInFee)
            _SummaryRow(
              title: lang.dineInCost,
              value:
                  '${state.dineInCost.toStringAsFixed(2)} ${lang.currencySarShort}',
            ),
          if (tobacoActive)
            _SummaryRow(
              title: lang.tobaccoVat,
              value:
                  '${state.tobaccoTaxAmount.toStringAsFixed(2)} ${lang.currencySarShort}',
            ),
          SizedBox(height: spacing.xs),
          _SummaryRow(
            title: lang.vatPrecentage(
              state.settingsModel?.vat?.vatDefaultValue ?? 0,
            ),
            value:
                '${state.vatAmount.toStringAsFixed(2)} ${lang.currencySarShort}',
          ),
          Divider(height: spacing.xl, color: theme.colorScheme.outlineVariant),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lang.grandTotal,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${state.grandTotal.toStringAsFixed(2)} ${lang.currencySarShort}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatefulWidget {
  const _SummaryRow({
    required this.title,
    required this.value,
    this.isSuccess = false,
    this.canEitDeliveryCost = false,
  });

  final String title;
  final String value;
  final bool isSuccess;
  final bool canEitDeliveryCost;

  @override
  State<_SummaryRow> createState() => _SummaryRowState();
}

class _SummaryRowState extends State<_SummaryRow> {
  bool _isEditing = false;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startEditing() {
    final state = context.read<CartBloc>().state;

    _controller.text = state.deliveryCost.toStringAsFixed(2);

    setState(() {
      _isEditing = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _isEditing = false;
    });
  }

  void _saveEditing() {
    final newCost = double.tryParse(_controller.text.trim());

    if (newCost == null || !newCost.isFinite || newCost < 0) {
      return;
    }

    context.read<CartBloc>().add(ChangeDeliveryCostEvent(newCost));

    setState(() {
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.isSuccess ? AppColors.green : null;
    final lang = S.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          widget.title,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color ?? theme.colorScheme.onPrimary,
          ),
        ),
        if (_isEditing && widget.canEitDeliveryCost)
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textAlign: TextAlign.end,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _saveEditing,
                  icon: const Icon(Icons.check, color: Colors.green),
                  tooltip: lang.save,
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: _cancelEditing,
                  icon: Icon(Icons.close, color: theme.colorScheme.error),
                  tooltip: lang.cancel,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          )
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.canEitDeliveryCost)
                TextButton(onPressed: _startEditing, child: Text(lang.edit)),
              Text(
                widget.value,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color ?? theme.colorScheme.onSecondary,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
