import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/field_definition.dart';
import '../models/field_type.dart';

/// Renders category field definitions into form controls.
/// Visibility follows dependsOn* rules with animated enter/exit.
class DynamicFieldsForm extends StatelessWidget {
  const DynamicFieldsForm({
    super.key,
    required this.fields,
    required this.values,
    required this.onChanged,
    this.showErrors = false,
    this.liveValidate = true,
    this.showBadges = true,
    this.collapsed = false,
  });

  final List<FieldDefinition> fields;
  final Map<String, dynamic> values;
  final void Function(String fieldKey, dynamic value) onChanged;
  final bool showErrors;
  final bool liveValidate;
  final bool showBadges;

  /// When true, only inactive/advanced styling is skipped — kept for API compat.
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final sorted = [...fields]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in sorted)
          _AnimatedFieldSlot(
            key: ValueKey(field.id),
            visible: field.isVisible(values),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _FieldControl(
                field: field,
                value: values[field.fieldKey],
                onChanged: (v) => onChanged(field.fieldKey, v),
                errorText: _errorFor(field, values[field.fieldKey]),
                showBadges: showBadges,
              ),
            ),
          ),
      ],
    );
  }

  String? _errorFor(FieldDefinition field, dynamic value) {
    if (!liveValidate && !showErrors) return null;
    final empty = _isEmpty(value);
    // Live: only show rule/format errors until submit; required waits for showErrors
    // unless the user already typed something invalid.
    if (empty) {
      if (showErrors && field.required) return '${field.label} is required';
      return null;
    }
    return validationError(field, value);
  }

  static bool _isEmpty(dynamic value) =>
      value == null ||
      (value is String && value.trim().isEmpty) ||
      (value is List && value.isEmpty);

  /// Non-required format/range errors (safe for live validation).
  static String? validationError(FieldDefinition field, dynamic value) {
    if (_isEmpty(value)) return null;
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
        return 'Must be at least ${rules.min}';
      }
      if (rules.max != null && n > rules.max!) {
        return 'Must be at most ${rules.max}';
      }
    }
    return null;
  }

  static String? _clientError(FieldDefinition field, dynamic value) {
    if (_isEmpty(value)) {
      if (field.required) return '${field.label} is required';
      return null;
    }
    return validationError(field, value);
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

class _AnimatedFieldSlot extends StatelessWidget {
  const _AnimatedFieldSlot({
    super.key,
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: visible ? 1 : 0,
        child: visible
            ? child
            : const SizedBox(width: double.infinity),
      ),
    );
  }
}

class _FieldControl extends StatelessWidget {
  const _FieldControl({
    required this.field,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.showBadges = true,
  });

  final FieldDefinition field;
  final dynamic value;
  final ValueChanged<dynamic> onChanged;
  final String? errorText;
  final bool showBadges;

  bool get _isValid =>
      errorText == null &&
      value != null &&
      !(value is String && value.toString().trim().isEmpty) &&
      !(value is List && (value as List).isEmpty);

  Widget _wrap(BuildContext context, Widget input) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBadges) ...[
          Text(
            field.label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _Badge(
                label: field.required ? 'Required' : 'Optional',
                color: field.required
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
              ),
              _Badge(
                label: field.type.label,
                color: const Color(0xFF3D5A80),
              ),
              if (field.hasDependency)
                const _Badge(
                  label: 'Conditional',
                  color: Color(0xFF8B5E3C),
                ),
              if (_isValid)
                _Badge(
                  label: 'Looks good',
                  color: const Color(0xFF2F6F4E),
                  icon: Icons.check_rounded,
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        input,
      ],
    );
  }

  String get _label =>
      showBadges ? field.label : (field.required ? '${field.label} *' : field.label);

  @override
  Widget build(BuildContext context) {
    final suffix = _isValid
        ? const Icon(Icons.check_circle, color: Color(0xFF2F6F4E), size: 20)
        : (errorText != null
            ? Icon(Icons.error_outline,
                color: Theme.of(context).colorScheme.error, size: 20)
            : null);

    switch (field.type) {
      case FieldType.textarea:
        return _wrap(
          context,
          TextFormField(
            initialValue: value?.toString() ?? '',
            maxLines: 4,
            decoration: InputDecoration(
              labelText: showBadges ? null : _label,
              hintText: field.placeholder,
              errorText: errorText,
              alignLabelWithHint: true,
              suffixIcon: suffix,
            ),
            onChanged: onChanged,
          ),
        );
      case FieldType.number:
        return _wrap(
          context,
          TextFormField(
            initialValue: value?.toString() ?? '',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
            ],
            decoration: InputDecoration(
              labelText: showBadges ? null : _label,
              hintText: field.placeholder,
              errorText: errorText,
              suffixIcon: suffix,
            ),
            onChanged: (s) {
              if (s.trim().isEmpty) {
                onChanged(null);
                return;
              }
              onChanged(num.tryParse(s) ?? s);
            },
          ),
        );
      case FieldType.date:
        final display = value?.toString();
        return _wrap(
          context,
          InputDecorator(
            decoration: InputDecoration(
              labelText: showBadges ? null : _label,
              errorText: errorText,
              suffixIcon: suffix,
            ),
            child: InkWell(
              onTap: () async {
                final initial =
                    DateTime.tryParse(display ?? '') ?? DateTime.now();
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
          ),
        );
      case FieldType.select:
        return _wrap(
          context,
          DropdownButtonFormField<String>(
            // ignore: deprecated_member_use
            value: value is String &&
                    field.options.any((o) => o.value == value)
                ? value as String
                : null,
            decoration: InputDecoration(
              labelText: showBadges ? null : _label,
              errorText: errorText,
              suffixIcon: suffix,
            ),
            items: [
              for (final opt in field.options)
                DropdownMenuItem(value: opt.value, child: Text(opt.label)),
            ],
            onChanged: onChanged,
          ),
        );
      case FieldType.radio:
        return _wrap(
          context,
          InputDecorator(
            decoration: InputDecoration(
              labelText: showBadges ? null : _label,
              errorText: errorText,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
          ),
        );
      case FieldType.multiSelect:
        final selected = value is List
            ? value.map((e) => e.toString()).toSet()
            : <String>{};
        return _wrap(
          context,
          InputDecorator(
            decoration: InputDecoration(
              labelText: showBadges ? null : _label,
              errorText: errorText,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
          ),
        );
      case FieldType.boolean:
        return _wrap(
          context,
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(showBadges ? 'Yes / No' : _label),
            value: value == true,
            onChanged: onChanged,
          ),
        );
      case FieldType.text:
        return _wrap(
          context,
          TextFormField(
            initialValue: value?.toString() ?? '',
            decoration: InputDecoration(
              labelText: showBadges ? null : _label,
              hintText: field.placeholder,
              errorText: errorText,
              suffixIcon: suffix,
            ),
            onChanged: onChanged,
          ),
        );
    }
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
