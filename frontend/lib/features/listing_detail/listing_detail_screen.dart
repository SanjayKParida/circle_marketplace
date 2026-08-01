import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../shared/widgets/async_body.dart';
import 'listing_detail_providers.dart';

class ListingDetailScreen extends ConsumerWidget {
  const ListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(listingDetailProvider(listingId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Listing')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(listingDetailProvider(listingId)),
        ),
        data: (listing) {
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              if (listing.images.isNotEmpty)
                SizedBox(
                  height: 260,
                  child: PageView.builder(
                    itemCount: listing.images.length,
                    itemBuilder: (context, i) {
                      return CachedNetworkImage(
                        imageUrl: listing.images[i].url,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => ColoredBox(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.08,
                          ),
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      );
                    },
                  ),
                )
              else
                Container(
                  height: 180,
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_outlined, size: 48),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (listing.category != null)
                      Text(
                        listing.category!.name.toUpperCase(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          letterSpacing: 1.1,
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      listing.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      listing.formattedPrice,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _MetaRow(label: 'Condition', value: listing.condition),
                    if (listing.sellerName != null &&
                        listing.sellerName!.isNotEmpty)
                      _MetaRow(label: 'Seller', value: listing.sellerName!),
                    _MetaRow(
                      label: 'Listed',
                      value: DateFormat.yMMMd().format(listing.createdAt.toLocal()),
                    ),
                    if (listing.description != null &&
                        listing.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'About',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(listing.description!),
                    ],
                    if (listing.enrichedFieldValues.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text(
                        'Details',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...listing.enrichedFieldValues.values.map(
                        (f) => _MetaRow(
                          label: f.label,
                          value: f.displayValue,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
