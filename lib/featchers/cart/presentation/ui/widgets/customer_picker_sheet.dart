// -----------------------------------------------------------------------------
// Customer picker — bottom sheet
//

import 'package:apex_restaurant/core/helpers/extensions.dart';
import 'package:apex_restaurant/core/helpers/size_helper.dart';
import 'package:apex_restaurant/core/router/routes.dart';
import 'package:apex_restaurant/core/shared/widgets/retry_state_view.dart';
import 'package:apex_restaurant/featchers/cart/data/models/get_client_request.dart';
import 'package:apex_restaurant/featchers/cart/data/models/pos_client_model.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_bloc.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/cart_event.dart';
import 'package:apex_restaurant/featchers/cart/presentation/ui/screens/add_customer_tablet.dart';
import 'package:apex_restaurant/generated/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class CustomerPickerSheet extends StatefulWidget {
  const CustomerPickerSheet({super.key, required this.persons});
  final List<PosClientModel> persons;

  @override
  State<CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<CustomerPickerSheet> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<CartBloc>().state.persons.isEmpty) {
        context.read<CartBloc>().add(
          LoadPersonsData(request: GetClientsRequest(isSupplier: false)),
        );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final icons = context.iconSizes;
    final lang = S.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final cartState = context.watch<CartBloc>().state;
    final sourcePersons = cartState.persons.isNotEmpty
        ? cartState.persons
        : widget.persons;
    final normalizedQuery = _searchController.text.trim().toLowerCase();
    final filteredPersons = normalizedQuery.isEmpty
        ? sourcePersons
        : sourcePersons.where((person) {
            final name = (person.arabicName ?? '').toLowerCase();
            final phone = (person.phone ?? '').toLowerCase();
            return name.contains(normalizedQuery) ||
                phone.contains(normalizedQuery);
          }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: EdgeInsets.only(bottom: bottomInset),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(spacing.radiusXl),
              topRight: Radius.circular(spacing.radiusXl),
            ),
          ),
          child: Column(
            children: [
              SizedBox(height: spacing.sm),
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(spacing.radiusPill),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.md,
                  spacing.md,
                  spacing.md,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Search field
                    TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: lang.searchCustomerHint,
                        hintStyle: theme.textTheme.bodyMedium,
                        prefixIcon: Icon(
                          Icons.search,
                          color: theme.colorScheme.tertiary,
                        ),
                        filled: true,
                        fillColor: theme.colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(spacing.radiusLg),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: spacing.sm,
                        ),
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                    // Add new customer button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          padding: EdgeInsets.symmetric(
                            vertical: spacing.sm + spacing.xxs,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              spacing.radiusLg,
                            ),
                          ),
                        ),
                        onPressed: () {
                          if (SizeHelper.isTablet) {
                            AddCustomerDialog.show(context);
                          } else {
                            Navigator.pop(context);
                            context.pushNamed(Routes.addCustomerScreen);
                          }
                        },
                        icon: Icon(Icons.person_add_alt_1, size: icons.sm),
                        label: Text(
                          lang.addNewCustomer,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                  ],
                ),
              ),
              Expanded(
                child: cartState.isLoadingPersons && sourcePersons.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : cartState.personsErrorMessage != null &&
                          sourcePersons.isEmpty
                    ? RetryStateView(
                        message: cartState.personsErrorMessage,
                        onRetry: () => context.read<CartBloc>().add(
                          LoadPersonsData(
                            request: GetClientsRequest(isSupplier: false),
                          ),
                        ),
                      )
                    : filteredPersons.isEmpty
                    ? RetryStateView(
                        isEmpty: true,
                        onRetry: () => context.read<CartBloc>().add(
                          LoadPersonsData(
                            request: GetClientsRequest(isSupplier: false),
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: EdgeInsets.symmetric(horizontal: spacing.md),
                        itemCount: filteredPersons.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          color: theme.colorScheme.outlineVariant,
                        ),
                        itemBuilder: (context, index) {
                          final person = filteredPersons[index];
                          return _CustomerPickerRow(
                            person: person,
                            onTap: () => Navigator.pop(context, person),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CustomerPickerRow extends StatelessWidget {
  const _CustomerPickerRow({required this.person, required this.onTap});

  final PosClientModel person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final icons = context.iconSizes;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: spacing.sm + spacing.xxs / 2,
          horizontal: spacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.arabicName ?? "",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (person.personPhones?.isNotEmpty == true) ...[
                    SizedBox(height: spacing.xxs / 2),
                    Text(
                      person.personPhones!.first.phoneNumber ?? "",
                      style: theme.textTheme.bodySmall?.copyWith(),
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSecondary,
              size: icons.md,
            ),
          ],
        ),
      ),
    );
  }
}
