import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/responsive.dart';
import '../../shared/dynamic_form/dynamic_fields_form.dart';
import '../../shared/models/field_definition.dart';
import 'admin_fields_providers.dart';
import 'admin_providers.dart';
import 'metadata_inspector_sheet.dart';

/// Demo screen: same DynamicFieldsForm as sell — no listing is created.
class SellerPreviewScreen extends ConsumerStatefulWidget {
  const SellerPreviewScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<SellerPreviewScreen> createState() =>
      _SellerPreviewScreenState();
}

class _SellerPreviewScreenState extends ConsumerState<SellerPreviewScreen> {
  String title = '';
  String price = '';
  String condition = 'Good';
  Map<String, dynamic> fieldValues = {};
  bool showPayload = false;

  static const _conditions = [
    'New',
    'Like New',
    'Good',
    'Fair',
    'For Parts',
  ];

  @override
  Widget build(BuildContext context) {
    final categoryAsync = ref.watch(categoryDetailProvider(widget.categoryId));
    final fieldsAsync = ref.watch(categoryFieldsProvider(widget.categoryId));
    final theme = Theme.of(context);
    final compact = Responsive.isCompact(context);

    final categoryName = categoryAsync.maybeWhen(
      data: (c) => c.name,
      orElse: () => 'Category',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(compact ? 'Preview' : 'Seller Preview'),
        actions: [
          IconButton(
            tooltip: 'Metadata Inspector',
            onPressed: () {
              final all = fieldsAsync.valueOrNull ?? const <FieldDefinition>[];
              showMetadataInspector(
                context,
                fields: all,
                values: fieldValues,
              );
            },
            icon: const Icon(Icons.account_tree_outlined),
          ),
          if (compact)
            IconButton(
              tooltip: showPayload ? 'Hide Payload' : 'Show Payload',
              onPressed: () => setState(() => showPayload = !showPayload),
              icon: Icon(
                showPayload
                    ? Icons.code_off_outlined
                    : Icons.data_object_outlined,
              ),
            )
          else
            TextButton(
              onPressed: () => setState(() => showPayload = !showPayload),
              child: Text(showPayload ? 'Hide Payload' : 'Show Payload'),
            ),
        ],
      ),
      body: fieldsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (allFields) {
          final fields = allFields.where((f) => f.isActive).toList()
            ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

          return ResponsiveContent(
            maxWidth: Responsive.formMaxWidth(context),
            padding: Responsive.pagePadding(context, bottom: 32, top: 12),
            child: ListView(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Seller Preview · $categoryName',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'This form is generated dynamically from the current category configuration. Changes here are not saved.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Listing details',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  onChanged: (v) => setState(() => title = v),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final sideBySide = constraints.maxWidth >= 480;
                    final priceField = TextFormField(
                      initialValue: price,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration:
                          const InputDecoration(labelText: 'Price (₹)'),
                      onChanged: (v) => setState(() => price = v),
                    );
                    final conditionField = DropdownButtonFormField<String>(
                      // ignore: deprecated_member_use
                      value:
                          _conditions.contains(condition) ? condition : 'Good',
                      decoration:
                          const InputDecoration(labelText: 'Condition'),
                      items: [
                        for (final c in _conditions)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => condition = v);
                      },
                    );
                    if (!sideBySide) {
                      return Column(
                        children: [
                          priceField,
                          const SizedBox(height: 12),
                          conditionField,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: priceField),
                        const SizedBox(width: 12),
                        Expanded(child: conditionField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Category fields',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Same DynamicFieldsForm used by the real sell flow.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(height: 12),
                if (fields.isEmpty)
                  Text(
                    'No active fields configured for this category.',
                    style: theme.textTheme.bodyMedium,
                  )
                else
                DynamicFieldsForm(
                  fields: fields,
                  values: fieldValues,
                  liveValidate: true,
                  showBadges: true,
                  onChanged: (key, value) {
                    setState(() {
                      final next = Map<String, dynamic>.from(fieldValues);
                      if (value == null) {
                        next.remove(key);
                      } else {
                        next[key] = value;
                      }
                      for (final f in fields) {
                        if (!f.isVisible(next)) next.remove(f.fieldKey);
                      }
                      fieldValues = next;
                    });
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => showMetadataInspector(
                    context,
                    fields: allFields,
                    values: fieldValues,
                  ),
                  icon: const Icon(Icons.account_tree_outlined),
                  label: const Text('Open Metadata Inspector'),
                ),
                if (showPayload) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Create-listing payload',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SelectableText(
                      _payloadJson(fields),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Text('Close preview'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _payloadJson(List<FieldDefinition> fields) {
    final visibleKeys = fields
        .where((f) => f.isVisible(fieldValues))
        .map((f) => f.fieldKey)
        .toSet();
    final fv = <String, dynamic>{};
    for (final e in fieldValues.entries) {
      if (visibleKeys.contains(e.key)) fv[e.key] = e.value;
    }

    final payload = {
      'categoryId': widget.categoryId,
      'title': title,
      'price': double.tryParse(price.trim()) ?? price,
      'condition': condition,
      'fieldValues': fv,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
