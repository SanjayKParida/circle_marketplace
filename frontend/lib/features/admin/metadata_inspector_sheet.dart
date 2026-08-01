import 'dart:convert';

import 'package:flutter/material.dart';

import '../../shared/models/field_definition.dart';
import '../../shared/models/field_type.dart';

/// Developer-mode sheet: metadata → widget → current value.
Future<void> showMetadataInspector(
  BuildContext context, {
  required List<FieldDefinition> fields,
  required Map<String, dynamic> values,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          final active = fields.where((f) => f.isActive).toList()
            ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Live Metadata Inspector',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'How category field definitions become sell-form widgets.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    itemCount: active.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final field = active[index];
                      return _InspectorTile(
                        field: field,
                        value: values[field.fieldKey],
                        visible: field.isVisible(values),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _InspectorTile extends StatelessWidget {
  const _InspectorTile({
    required this.field,
    required this.value,
    required this.visible,
  });

  final FieldDefinition field;
  final dynamic value;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ExpansionTile(
        title: Text(
          field.label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${field.type.label} · ${field.required ? 'Required' : 'Optional'}'
          '${visible ? '' : ' · Hidden by condition'}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _block(
            context,
            'JSON definition',
            const JsonEncoder.withIndent('  ').convert(_json(field)),
          ),
          const SizedBox(height: 10),
          _block(
            context,
            'Generated widget',
            _widgetName(field.type),
          ),
          const SizedBox(height: 10),
          _block(
            context,
            'Current value',
            value == null ? 'null' : jsonEncode(value),
          ),
          if (!visible) ...[
            const SizedBox(height: 8),
            Text(
              'Hidden because “${field.dependsOnFieldKey}” ≠ “${field.dependsOnValue}”.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _block(BuildContext context, String title, String body) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(10),
          ),
          child: SelectableText(
            body,
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> _json(FieldDefinition f) => {
        'fieldKey': f.fieldKey,
        'label': f.label,
        'type': f.type.apiValue,
        'required': f.required,
        'displayOrder': f.displayOrder,
        if (f.placeholder != null) 'placeholder': f.placeholder,
        if (f.options.isNotEmpty)
          'options': f.options.map((o) => o.toJson()).toList(),
        if (f.hasDependency) ...{
          'dependsOnFieldKey': f.dependsOnFieldKey,
          'dependsOnValue': f.dependsOnValue,
        },
      };

  String _widgetName(FieldType type) {
    switch (type) {
      case FieldType.text:
        return 'TextFormField';
      case FieldType.textarea:
        return 'TextFormField (multiline)';
      case FieldType.number:
        return 'TextFormField (numeric)';
      case FieldType.date:
        return 'DatePicker via InputDecorator';
      case FieldType.select:
        return 'DropdownButtonFormField';
      case FieldType.radio:
        return 'RadioListTile group';
      case FieldType.multiSelect:
        return 'FilterChip wrap';
      case FieldType.boolean:
        return 'SwitchListTile';
    }
  }
}
