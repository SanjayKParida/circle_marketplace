import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/models/field_definition.dart';
import '../../shared/models/sell_prefill.dart';

/// Local PDP-style preview before publishing (no API call).
class ListingPreviewScreen extends StatelessWidget {
  const ListingPreviewScreen({
    super.key,
    required this.categoryName,
    required this.prefill,
    required this.fields,
    required this.onPublish,
    this.isPublishing = false,
  });

  final String categoryName;
  final SellPrefill prefill;
  final List<FieldDefinition> fields;
  final VoidCallback onPublish;
  final bool isPublishing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = double.tryParse(prefill.price.trim());
    final priceLabel = price == null
        ? prefill.price
        : (price == price.roundToDouble()
            ? '₹${price.toStringAsFixed(0)}'
            : '₹${price.toStringAsFixed(2)}');

    final visibleFields = fields
        .where((f) => f.isVisible(prefill.fieldValues))
        .toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    return Scaffold(
      appBar: AppBar(title: const Text('Preview listing')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Keep editing'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: isPublishing ? null : onPublish,
                  child: isPublishing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Publish'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'This is how buyers will see your listing. Nothing is published yet.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (prefill.imageUrl.trim().isNotEmpty)
            SizedBox(
              height: 240,
              child: CachedNetworkImage(
                imageUrl: prefill.imageUrl.trim(),
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => _PlaceholderImage(theme: theme),
              ),
            )
          else
            _PlaceholderImage(theme: theme, height: 180),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoryName.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 1.1,
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  prefill.title.isEmpty ? 'Untitled listing' : prefill.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  priceLabel.isEmpty ? '₹—' : priceLabel,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                _row('Condition', prefill.condition),
                if (prefill.sellerName.isNotEmpty)
                  _row('Seller', prefill.sellerName),
                _row('Listed', DateFormat.yMMMd().format(DateTime.now())),
                if (prefill.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'About',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(prefill.description),
                ],
                if (visibleFields.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Details',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final f in visibleFields)
                    _row(
                      f.label,
                      _display(prefill.fieldValues[f.fieldKey]),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _display(dynamic value) {
    if (value == null) return '—';
    if (value is bool) return value ? 'Yes' : 'No';
    if (value is List) return value.map((e) => e.toString()).join(', ');
    return value.toString();
  }
}

class _PlaceholderImage extends StatelessWidget {
  const _PlaceholderImage({required this.theme, this.height = 240});

  final ThemeData theme;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, size: 48),
    );
  }
}
