import 'package:apex_restaurant/core/helpers/restaurant_constants.dart';
import 'package:apex_restaurant/core/shared/widgets/date_text_field.dart';

import '../../../../../core/helpers/extensions.dart';
import '../../bloc/cart_bloc.dart';
import '../../bloc/cart_event.dart'; // Remove if events are a `part` of cart_bloc.dart
import '../../bloc/cart_state.dart';
import '../../../../../generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Displays the order number, invoice number and invoice date in a
/// single info bar at the top of the cart screen.
class HeaderInfoCard extends StatelessWidget {
  const HeaderInfoCard({super.key, this.canChangeDate = true});

  /// Set to false to make the date read-only.
  final bool canChangeDate;

  Future<void> _pickInvoiceDate(BuildContext context) async {
    final bloc = context.read<CartBloc>();
    final dateTime = await DateTextField.pickDateTime(
      context,
      type: DateTextFieldType.date,
    );
    if (!context.mounted || dateTime == null) return;

    bloc.add(UpdateInvoiceDateEvent(invoiceDate: dateTime));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final lang = S.of(context);
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.md,
            vertical: spacing.sm,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface,
            borderRadius: BorderRadius.circular(spacing.radiusLg),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                HeaderInfoItem(
                  title: lang.orderNumber,
                  value: state.orderNumber?.toString() ?? "0",
                ),
                VerticalDivider(
                  color: theme.colorScheme.outlineVariant,
                  width: 2,
                  thickness: 1,
                ),
                HeaderInfoItem(
                  title: lang.invoiceNumber,
                  value: state.invoiceCode ?? "",
                  isValueBlue: true,
                ),
                VerticalDivider(
                  color: theme.colorScheme.outlineVariant,
                  width: 2,
                  thickness: 1,
                ),
                HeaderInfoItem(
                  title: lang.date,
                  value: RestaurantConstants.dateFormat.format(
                    state.restoredInvoiceDate ?? DateTime.now(),
                  ),
                  onClick: canChangeDate
                      ? () => _pickInvoiceDate(context)
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A single labeled value inside [HeaderInfoCard].
class HeaderInfoItem extends StatelessWidget {
  const HeaderInfoItem({
    super.key,
    required this.title,
    required this.value,
    this.isValueBlue = false,
    this.onClick,
  });

  final String title;
  final String value;
  final bool isValueBlue;
  final VoidCallback? onClick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onClick,
      child: Column(
        children: [
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: context.spacing.xxs),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isValueBlue
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
