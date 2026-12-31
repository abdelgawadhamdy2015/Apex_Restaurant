import 'package:apex_restaurant/core/helpers/size_helper.dart';
import 'package:apex_restaurant/featchers/cart/presentation/ui/screens/add_customer_tablet.dart';

import '../../../../../core/helpers/extensions.dart';
import '../../../../../core/router/routes.dart';
import '../../../../../core/shared/widgets/app_radio_group.dart';
import '../../../data/models/pos_client_model.dart';
import '../../bloc/cart_bloc.dart';
import '../../bloc/cart_event.dart';
import '../../../../../generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AddressPickerSheet extends StatelessWidget {
  const AddressPickerSheet({
    super.key,
    required this.addresses,
    required this.selectedAddress,
  });

  final List<ClientAddressModel> addresses;
  final ClientAddressModel? selectedAddress;

  static void show(
    BuildContext context, {
    required CartBloc cartBloc,
    required List<ClientAddressModel> addresses,
    required ClientAddressModel? selectedAddress,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cartBloc,
        child: AddressPickerSheet(
          addresses: addresses,
          selectedAddress: selectedAddress,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final lang = S.of(context);
    final canEdit = context.select((CartBloc bloc) => bloc.state.canEdit);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(spacing.radiusPill),
        ),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                lang.changeAddress,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: spacing.md),
              _AddNewAddressButton(enabled: canEdit),
              SizedBox(height: spacing.md),
              if (addresses.isNotEmpty)
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: addresses.length,
                    separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
                    itemBuilder: (context, index) =>
                        addresses[index].fullAddress.isNotEmpty
                        ? _AddressOption(
                            address: addresses[index],
                            selectedAddressId: selectedAddress?.id,
                            enabled: canEdit,
                          )
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddNewAddressButton extends StatelessWidget {
  const _AddNewAddressButton({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final lang = S.of(context);

    return InkWell(
      onTap: enabled
          ? () {
              final selectedPerson = context
                  .read<CartBloc>()
                  .state
                  .selectedPerson;
              if (SizeHelper.isTablet) {
                AddCustomerDialog.show(context, selectedPerson: selectedPerson);
              } else {
                Navigator.pop(context);
                context.pushNamed(
                  Routes.addCustomerScreen,
                  extra: selectedPerson,
                );
              }
            }
          : null,
      borderRadius: BorderRadius.circular(spacing.radiusMd),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          vertical: spacing.sm + spacing.xxs,
          horizontal: spacing.md,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface,
          borderRadius: BorderRadius.circular(spacing.radiusMd),
          border: Border.all(
            color: enabled
                ? theme.colorScheme.secondary
                : theme.colorScheme.outlineVariant,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Text(
          '+ ${lang.addNewAddress}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: enabled ? theme.colorScheme.secondary : theme.disabledColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _AddressOption extends StatelessWidget {
  const _AddressOption({
    required this.address,
    required this.selectedAddressId,
    required this.enabled,
  });

  final ClientAddressModel address;
  final int? selectedAddressId;
  final bool enabled;

  void _select(BuildContext context) {
    if (!enabled) return;
    context.read<CartBloc>().add(ChangeAddressEvent(address));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final isSelected = address.id == selectedAddressId;

    return InkWell(
      onTap: enabled ? () => _select(context) : null,
      borderRadius: BorderRadius.circular(spacing.radiusMd),
      child: Container(
        padding: EdgeInsets.all(spacing.sm),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.05)
              : null,
          borderRadius: BorderRadius.circular(spacing.radiusMd),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppRadioGroup<int>(
              value: address.id,
              groupValue: selectedAddressId,
              onChanged: (_) => _select(context),
              label: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.city ?? '',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: spacing.xxs),
                  Text(
                    address.fullAddress,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
