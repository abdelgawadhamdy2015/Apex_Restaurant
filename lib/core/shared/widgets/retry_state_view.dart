import 'package:material_ui/material_ui.dart';

import '../../../generated/l10n.dart';

/// A reusable inline state for failed or empty data requests.
///
/// Keeping the retry action inside the current page lets users recover
/// without closing dialogs, changing tabs, or navigating away.
class RetryStateView extends StatelessWidget {
  const RetryStateView({
    super.key,
    required this.onRetry,
    this.message,
    this.isEmpty = false,
    this.isLoading = false,
  });

  final VoidCallback onRetry;
  final String? message;
  final bool isEmpty;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isEmpty ? Icons.inbox_outlined : Icons.cloud_off_outlined,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                message ??
                    (isEmpty ? l10n.noDataFound : l10n.somethingWentWrong),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: isLoading ? null : onRetry,
                icon: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
