import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/layout/responsive.dart';
import '../../shared/models/listing.dart';
import '../../shared/widgets/async_body.dart';
import 'listing_detail_providers.dart';

class ListingDetailScreen extends ConsumerWidget {
  const ListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(listingDetailProvider(listingId));
    final wide = Responsive.isExpanded(context);
    final maxWidth = Responsive.contentMaxWidth(context);
    final pad = Responsive.pagePadding(context, bottom: 32, top: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listing'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to home',
          onPressed: () => context.go('/'),
        ),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(listingDetailProvider(listingId)),
        ),
        data: (listing) {
          final gallery = _ImageGallery(
            listing: listing,
            height: wide ? 360 : (Responsive.isCompact(context) ? 240 : 300),
          );
          final details = _ListingDetails(listing: listing);

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: wide
                  ? SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        pad.left,
                        16,
                        pad.right,
                        pad.bottom,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: gallery),
                          const SizedBox(width: 28),
                          Expanded(flex: 6, child: details),
                        ],
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.only(bottom: pad.bottom),
                      children: [
                        gallery,
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            pad.left,
                            20,
                            pad.right,
                            0,
                          ),
                          child: details,
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _ImageGallery extends StatelessWidget {
  const _ImageGallery({required this.listing, required this.height});

  final Listing listing;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (listing.images.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: height * 0.7,
          color: theme.colorScheme.primary.withValues(alpha: 0.08),
          alignment: Alignment.center,
          child: const Icon(Icons.image_outlined, size: 48),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(
        Responsive.isExpanded(context) ? 16 : 0,
      ),
      child: SizedBox(
        height: height,
        child: PageView.builder(
          itemCount: listing.images.length,
          itemBuilder: (context, i) {
            return CachedNetworkImage(
              imageUrl: listing.images[i].url,
              fit: BoxFit.cover,
              width: double.infinity,
              errorWidget: (_, _, _) => ColoredBox(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                child: const Icon(Icons.broken_image_outlined),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ListingDetails extends StatelessWidget {
  const _ListingDetails({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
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
        if (listing.sellerName != null && listing.sellerName!.isNotEmpty)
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
    final narrow = Responsive.widthOf(context) < 360;

    if (narrow) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Responsive.isCompact(context) ? 100 : 120,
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
