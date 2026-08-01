import 'package:flutter/material.dart';

import 'empty_state.dart';
import 'shimmer_box.dart';

class AsyncBody extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.child,
    this.isEmpty = false,
    this.emptyMessage = 'Nothing here yet',
    this.emptyTitle,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.useShimmer = false,
  });

  final bool isLoading;
  final Object? error;
  final VoidCallback onRetry;
  final Widget child;
  final bool isEmpty;
  final String emptyMessage;
  final String? emptyTitle;
  final IconData emptyIcon;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final bool useShimmer;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return useShimmer
          ? const ListingGridSkeleton()
          : const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return ErrorView(message: error.toString(), onRetry: onRetry);
    }
    if (isEmpty) {
      return EmptyState(
        icon: emptyIcon,
        title: emptyTitle ?? emptyMessage.split('\n').first,
        subtitle: emptyMessage.contains('\n')
            ? emptyMessage.split('\n').skip(1).join('\n')
            : null,
        actionLabel: emptyActionLabel,
        onAction: onEmptyAction,
      );
    }
    return child;
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final clean = message.replaceFirst('ApiException', 'Error');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              clean,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
