import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/field_definition.dart';
import '../models/field_type.dart';

/// Renders category field definitions into form controls.
/// No per-category widgets — visibility follows dependsOn* rules.
class DynamicFieldsForm extends StatelessWidget {
  const DynamicFieldsForm({
    super.key,
    required this.fields,
    required this.values,
    required this.onChanged,
    this.showErrors = false,
  });

  final List<FieldDefinition> fields;
  final Map<String, dynamic> values;
  final void Function(String fieldKey, dynamic value) onChanged;
  final bool showErrors;

  @override
  Widget build(BuildContext context) {
    final sorted = [...fields]..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    final visible = sorted.where((f) => f.isVisible(values)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in visible) ...[
          _FieldControl(
            field: field,
            value: values[field.fieldKey],
            onChanged: (v) => onChanged(field.fieldKey, v),
            errorText: showErrors ? _clientError(field, values[field.fieldKey]) : null,
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  static String? _clientError(FieldDefinition field, dynamic value) {
    final empty = value == null ||
        (value is String && value.trim().isEmpty) ||
        (value is List && value.isEmpty);

    if (field.required && empty) {
      return '${field.label} is required';
    }
    if (empty) return null;

    final rules = field.validation;
    if (field.type == FieldType.text || field.type == FieldType.textarea) {
      final s = value.toString();
      if (rules.minLength != null && s.length < rules.minLength!) {
        return 'Min ${rules.minLength} characters';
      }
      if (rules.maxLength != null && s.length > rules.maxLength!) {
        return 'Max ${rules.maxLength} characters';
      }
    }
    if (field.type == FieldType.number) {
      final n = value is num ? value : num.tryParse(value.toString());
      if (n == null) return 'Enter a valid number';
      if (rules.min != null && n < rules.min!) {
        return 'Min ${rules.min}';
      }
      if (rules.max != null && n > rules.max!) {
        return 'Max ${rules.max}';
      }
    }
    return null;
  }

  /// Returns first client-side validation error, or null if OK.
  static String? validateAll(
    List<FieldDefinition> fields,
    Map<String, dynamic> values,
  ) {
    for (final field in fields) {
      if (!field.isVisible(values)) continue;
      final err = _clientError(field, values[field.fieldKey]);
      if (err != null) return err;
    }
    return null;
  }
}

class _FieldControl extends StatelessWidget {
  const _FieldControl({
    required this.field,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final FieldDefinition field;
  final dynamic value;
  final ValueChanged<dynamic> onChanged;
  final String? errorText;

  String get _label =>
      field.required ? '${field.label} *' : field.label;

  @override
  Widget build(BuildContext context) {
    switch (field.type) {
      case FieldType.textarea:
        return TextFormField(
          initialValue: value?.toString() ?? '',
          maxLines: 4,
          decoration: InputDecoration(
            labelText: _label,
            hintText: field.placeholder,
            errorText: errorText,
            alignLabelWithHint: true,
          ),
          onChanged: onChanged,
        );
      case FieldType.number:
        return TextFormField(
          initialValue: value?.toString() ?? '',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
          ],
          decoration: InputDecoration(
            labelText: _label,
            hintText: field.placeholder,
            errorText: errorText,
          ),
          onChanged: (s) {
            if (s.trim().isEmpty) {
              onChanged(null);
              return;
            }
            onChanged(num.tryParse(s) ?? s);
          },
        );
      case FieldType.date:
        final display = value?.toString();
        return InputDecorator(
          decoration: InputDecoration(
            labelText: _label,
            errorText: errorText,
          ),
          child: InkWell(
            onTap: () async {
              final initial = DateTime.tryParse(display ?? '') ?? DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(1990),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                onChanged(DateFormat('yyyy-MM-dd').format(picked));
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                display?.isNotEmpty == true ? display! : 'Select date',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: display?.isNotEmpty == true
                          ? null
                          : Theme.of(context).hintColor,
                    ),
              ),
            ),
          ),
        );
      case FieldType.select:
        return DropdownButtonFormField<String>(
          // ignore: deprecated_member_use
          value: value is String &&
                  field.options.any((o) => o.value == value)
              ? value as String
              : null,
          decoration: InputDecoration(
            labelText: _label,
            errorText: errorText,
          ),
          items: [
            for (final opt in field.options)
              DropdownMenuItem(value: opt.value, child: Text(opt.label)),
          ],
          onChanged: onChanged,
        );
      case FieldType.radio:
        return InputDecorator(
          decoration: InputDecoration(
            labelText: _label,
            errorText: errorText,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Column(
            children: [
              for (final opt in field.options)
                RadioListTile<String>(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(opt.label),
                  value: opt.value,
                  // ignore: deprecated_member_use
                  groupValue: value as String?,
                  onChanged: onChanged,
                ),
            ],
          ),
        );
      case FieldType.multiSelect:
        final selected = value is List
            ? value.map((e) => e.toString()).toSet()
            : <String>{};
        return InputDecorator(
          decoration: InputDecoration(
            labelText: _label,
            errorText: errorText,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Wrap(
            spacing: 8,
            children: [
              for (final opt in field.options)
                FilterChip(
                  label: Text(opt.label),
                  selected: selected.contains(opt.value),
                  onSelected: (on) {
                    final next = <String>{...selected};
                    if (on) {
                      next.add(opt.value);
                    } else {
                      next.remove(opt.value);
                    }
                    onChanged(next.toList());
                  },
                ),
            ],
          ),
        );
      case FieldType.boolean:
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(_label),
          value: value == true,
          onChanged: onChanged,
        );
      case FieldType.text:
        return TextFormField(
          initialValue: value?.toString() ?? '',
          decoration: InputDecoration(
            labelText: _label,
            hintText: field.placeholder,
            errorText: errorText,
          ),
          onChanged: onChanged,
        );
    }
  }
}
