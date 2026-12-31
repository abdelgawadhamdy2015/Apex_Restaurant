import 'package:apex_restaurant/core/themes/app_colors.dart';
import 'package:apex_restaurant/core/themes/app_spacing_theme.dart';
import 'package:apex_restaurant/featchers/cart/data/models/get_client_request.dart';
import 'package:apex_restaurant/featchers/cart/presentation/ui/screens/add_customer_tablet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/shared/widgets/retry_state_view.dart';
import '../../../../generated/l10n.dart';
import '../../../cart/data/models/pos_client_model.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../cart/presentation/bloc/cart_state.dart';

class CustomersTabletView extends StatefulWidget {
  const CustomersTabletView({super.key});

  @override
  State<CustomersTabletView> createState() => _CustomersTabletViewState();
}

class _CustomersTabletViewState extends State<CustomersTabletView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final lang = S.of(context);

    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final filteredPersons = state.persons.where((person) {
          if (_searchQuery.isEmpty) return true;
          final query = _searchQuery.toLowerCase();
          final arabicName = (person.arabicName ?? '').toLowerCase();
          final latinName = (person.latinName ?? '').toLowerCase();
          final phone =
              (person.personPhones?.isNotEmpty == true
                      ? person.personPhones!.first.phoneNumber ?? ''
                      : '')
                  .toLowerCase();

          return arabicName.contains(query) ||
              latinName.contains(query) ||
              phone.contains(query) ||
              (person.phone ?? '').toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          body: Padding(
            padding: EdgeInsets.all(spacing.lg),
            child: Column(
              children: [
                // Search and add customer actions.
                _buildTopHeaderBar(context, theme, spacing, lang),
                SizedBox(height: spacing.md),

                // Data Table Container
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(spacing.radiusLg),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildTableHeader(theme, spacing, lang),
                        const Divider(height: 1),
                        Expanded(
                          child: state.isLoadingPersons
                              ? const Center(child: CircularProgressIndicator())
                              : state.personsErrorMessage != null &&
                                    state.persons.isEmpty
                              ? RetryStateView(
                                  message: state.personsErrorMessage,
                                  onRetry: () => context.read<CartBloc>().add(
                                    LoadPersonsData(
                                      request: GetClientsRequest(
                                        pageNumber: 1,
                                        pageSize: 1000,
                                        isSupplier: false,
                                      ),
                                    ),
                                  ),
                                )
                              : filteredPersons.isEmpty
                              ? RetryStateView(
                                  isEmpty: true,
                                  onRetry: () => context.read<CartBloc>().add(
                                    LoadPersonsData(
                                      request: GetClientsRequest(
                                        pageNumber: 1,
                                        pageSize: 1000,
                                        isSupplier: false,
                                      ),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: filteredPersons.length,
                                  separatorBuilder: (_, _) =>
                                      const Divider(height: 1),
                                  itemBuilder: (context, index) {
                                    return _buildTableRow(
                                      context,
                                      theme,
                                      spacing,
                                      filteredPersons[index],
                                      index + 1,
                                    );
                                  },
                                ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: EdgeInsets.all(spacing.sm),
                          child: Text(
                            '${lang.customers} : ${filteredPersons.length} ',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Top Search & Add Customer Action Bar
  Widget _buildTopHeaderBar(
    BuildContext context,
    ThemeData theme,
    AppSpacing spacing,
    S lang,
  ) {
    return Container(
      padding: EdgeInsets.all(spacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(spacing.radiusLg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          // Add New Customer Button
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                AddCustomerDialog.show(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(horizontal: spacing.lg),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(spacing.radiusMd),
                ),
                elevation: 0,
              ),
              icon: Icon(
                Icons.person_add_alt_1_outlined,
                size: 20,
                color: AppColors.white,
              ),
              label: Text(
                lang.addNewCustomer,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: spacing.md),

          // Search Field
          Expanded(
            child: SizedBox(
              height: 48,
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: lang.searchCustomerHint,
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                  suffixIcon: Icon(
                    Icons.search,
                    color: theme.colorScheme.primary,
                  ),
                  fillColor: theme.colorScheme.surface,
                  filled: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: spacing.md,
                    vertical: spacing.xs,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(spacing.radiusMd),
                    borderSide: BorderSide(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(spacing.radiusMd),
                    borderSide: BorderSide(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Header Row matching mockup fields
  Widget _buildTableHeader(ThemeData theme, AppSpacing spacing, S lang) {
    return Container(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      padding: EdgeInsets.symmetric(
        horizontal: spacing.lg,
        vertical: spacing.md,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              '#',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              lang.customer,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              lang.phone,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              lang.city,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            width: 120,
            child: Center(
              child: Text(
                lang.actions,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Individual Table Row
  Widget _buildTableRow(
    BuildContext context,
    ThemeData theme,
    AppSpacing spacing,
    PosClientModel person,
    int index,
  ) {
    final String serialNumber = index.toString().padLeft(3, '0');
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final String clientName = isArabic
        ? (person.arabicName ?? person.latinName ?? '')
        : (person.latinName ?? person.arabicName ?? '');
    final String phone = (person.personPhones?.isNotEmpty == true)
        ? person.personPhones?.first.phoneNumber ?? ''
        : '---';
    final city = (person.personAddress?.isNotEmpty == true
        ? person.personAddress!.first.city ?? ''
        : '---');

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.lg,
        vertical: spacing.sm,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              serialNumber,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              clientName,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              phone,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              city,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          // Customer editing is supported by the API; deletion is hidden until
          // a delete-client endpoint/use case is available.
          SizedBox(
            width: 120,
            child: Center(
              child: _buildActionButton(
                icon: Icons.edit_outlined,
                color: const Color(0xFF0284C7),
                backgroundColor: const Color(0xFFE0F2FE),
                onPressed: () =>
                    AddCustomerDialog.show(context, selectedPerson: person),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
