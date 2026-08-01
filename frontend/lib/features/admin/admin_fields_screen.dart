import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/responsive.dart';
import '../../core/network/api_exception.dart';
import '../../shared/models/field_definition.dart';
import '../../shared/models/field_type.dart';
import '../../shared/widgets/async_body.dart';
import 'admin_fields_providers.dart';
import 'admin_providers.dart';
import 'admin_stats_providers.dart';

class AdminFieldsScreen extends ConsumerStatefulWidget {
  const AdminFieldsScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<AdminFieldsScreen> createState() => _AdminFieldsScreenState();
}

class _AdminFieldsScreenState extends ConsumerState<AdminFieldsScreen> {
  String get categoryId => widget.categoryId;

  String _query = '';
  bool _activeOpen = true;
  bool _inactiveOpen = true;

  @override
  Widget build(BuildContext context) {
    final categoryAsync = ref.watch(categoryDetailProvider(categoryId));
    final fieldsAsync = ref.watch(categoryFieldsProvider(categoryId));
    final compact = Responsive.isCompact(context);
    final pad = Responsive.pagePadding(context, bottom: 100, top: 8);
    final maxWidth = Responsive.formMaxWidth(context);

    final title = categoryAsync.maybeWhen(
      data: (c) => c.name,
      orElse: () => 'Fields',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(compact ? 'Fields' : '$title · Fields'),
        actions: [
          if (compact)
            IconButton(
              tooltip: 'Seller Preview',
              onPressed: () =>
                  context.push('/admin/categories/$categoryId/preview'),
              icon: const Icon(Icons.visibility_outlined),
            )
          else
            TextButton.icon(
              onPressed: () =>
                  context.push('/admin/categories/$categoryId/preview'),
              icon: const Icon(Icons.visibility_outlined, size: 20),
              label: const Text('Preview'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openFieldEditor(context, ref),
        child: const Icon(Icons.add),
      ),
      body: fieldsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(categoryFieldsProvider(categoryId)),
        ),
        data: (fields) {
          if (fields.isEmpty) {
            return const Center(
              child: Text('No fields yet. Add one to drive the sell form.'),
            );
          }

          final q = _query.trim().toLowerCase();
          bool matches(FieldDefinition f) {
            if (q.isEmpty) return true;
            return f.label.toLowerCase().contains(q) ||
                f.fieldKey.toLowerCase().contains(q) ||
                f.type.label.toLowerCase().contains(q);
          }

          final active =
              fields.where((f) => f.isActive && matches(f)).toList();
          final inactive =
              fields.where((f) => !f.isActive && matches(f)).toList();

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding:
                        EdgeInsets.fromLTRB(pad.left, pad.top, pad.right, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            decoration: InputDecoration(
                              hintText: 'Search fields…',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      onPressed: () =>
                                          setState(() => _query = ''),
                                      icon: const Icon(Icons.clear),
                                    ),
                            ),
                            onChanged: (v) => setState(() => _query = v),
                          ),
                          const SizedBox(height: 12),
                          _SectionHeader(
                            title: 'Active',
                            subtitle:
                                'Drag to reorder. Seller Preview and Sell use this order.',
                            open: _activeOpen,
                            onToggle: () =>
                                setState(() => _activeOpen = !_activeOpen),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_activeOpen) ...[
                    if (active.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: pad.left,
                            vertical: 8,
                          ),
                          child: Text(
                            q.isEmpty
                                ? 'No active fields.'
                                : 'No active fields match “$_query”.',
                          ),
                        ),
                      )
                    else if (q.isNotEmpty)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: pad.left),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final f = active[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _FieldCard(
                                  field: f,
                                  allFields: fields,
                                  onEdit: () => _openFieldEditor(
                                    context,
                                    ref,
                                    existing: f,
                                  ),
                                  onDeactivate: () =>
                                      _confirmDeactivate(context, ref, f),
                                ),
                              );
                            },
                            childCount: active.length,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: pad.left),
                        sliver: SliverReorderableList(
                          itemCount: active.length,
                          onReorder: (oldIndex, newIndex) async {
                            final next = [...active];
                            if (newIndex > oldIndex) newIndex -= 1;
                            final item = next.removeAt(oldIndex);
                            next.insert(newIndex, item);
                            try {
                              await ref
                                  .read(adminFieldActionsProvider)
                                  .reorder(
                                    categoryId,
                                    next.map((f) => f.id).toList(),
                                  );
                              ref.invalidate(adminStatsProvider);
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(_msg(e))),
                              );
                            }
                          },
                          itemBuilder: (context, index) {
                            final f = active[index];
                            return Padding(
                              key: ValueKey(f.id),
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _FieldCard(
                                field: f,
                                allFields: fields,
                                dragHandle: ReorderableDragStartListener(
                                  index: index,
                                  child: const Icon(Icons.drag_handle),
                                ),
                                onEdit: () => _openFieldEditor(
                                  context,
                                  ref,
                                  existing: f,
                                ),
                                onDeactivate: () =>
                                    _confirmDeactivate(context, ref, f),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      pad.left,
                      8,
                      pad.right,
                      pad.bottom,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionHeader(
                            title: 'Inactive',
                            subtitle:
                                'Hidden from the sell form. Reactivate or delete permanently.',
                            open: _inactiveOpen,
                            onToggle: () => setState(
                              () => _inactiveOpen = !_inactiveOpen,
                            ),
                            muted: true,
                          ),
                          if (_inactiveOpen) ...[
                            if (inactive.isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  q.isEmpty
                                      ? 'No inactive fields.'
                                      : 'No inactive fields match “$_query”.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.55),
                                      ),
                                ),
                              )
                            else
                              for (final f in inactive) ...[
                                _FieldCard(
                                  field: f,
                                  allFields: fields,
                                  onEdit: () => _openFieldEditor(
                                    context,
                                    ref,
                                    existing: f,
                                  ),
                                  onReactivate: () =>
                                      _reactivate(context, ref, f),
                                  onHardDelete: () =>
                                      _confirmHardDelete(context, ref, f),
                                ),
                                const SizedBox(height: 8),
                              ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openFieldEditor(
    BuildContext context,
    WidgetRef ref, {
    FieldDefinition? existing,
  }) async {
    final isEdit = existing != null;
    final keyCtrl = TextEditingController(text: existing?.fieldKey ?? '');
    final labelCtrl = TextEditingController(text: existing?.label ?? '');
    final placeholderCtrl =
        TextEditingController(text: existing?.placeholder ?? '');
    final optionsCtrl = TextEditingController(
      text: existing?.options.map((o) => o.value).join(', ') ?? '',
    );

    final siblingFields =
        ref.read(categoryFieldsProvider(categoryId)).valueOrNull ??
            const <FieldDefinition>[];
    final parentChoices = siblingFields
        .where((f) => f.isActive && f.id != existing?.id)
        .toList();

    String? dependsOnKey = existing?.dependsOnFieldKey;
    if (dependsOnKey != null &&
        !parentChoices.any((f) => f.fieldKey == dependsOnKey)) {
      dependsOnKey = null;
    }
    String? dependsOnValue = existing?.dependsOnValue;

    var type = existing?.type ?? FieldType.text;
    var required = existing?.required ?? false;
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxWidth: Responsive.isCompact(context)
            ? double.infinity
            : Responsive.formMaxWidth(context),
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 8,
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final theme = Theme.of(context);
              final needsOptions = type == FieldType.select ||
                  type == FieldType.radio ||
                  type == FieldType.multiSelect;
              FieldDefinition? parentField;
              for (final f in parentChoices) {
                if (f.fieldKey == dependsOnKey) {
                  parentField = f;
                  break;
                }
              }
              final parentOptions =
                  parentField?.options ?? const <FieldOption>[];
              final useOptionPicker = parentOptions.isNotEmpty;

              return Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isEdit ? 'Edit field' : 'New field',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: labelCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Label shown to seller *',
                          hintText: 'Under Warranty',
                          helperText: 'What the seller reads on the sell form',
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: keyCtrl,
                        enabled: !isEdit,
                        decoration: const InputDecoration(
                          labelText: 'Internal field key *',
                          hintText: 'under_warranty',
                          helperText:
                              'Machine ID for the API (sellers never see this)',
                        ),
                        validator: (v) {
                          if (isEdit) return null;
                          if (v == null || v.trim().isEmpty) return 'Required';
                          if (!RegExp(r'^[a-z][a-z0-9_-]*$')
                              .hasMatch(v.trim())) {
                            return 'Use lowercase letters, numbers, _ or -';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<FieldType>(
                        // ignore: deprecated_member_use
                        value: type,
                        decoration: const InputDecoration(
                          labelText: 'Input type',
                          helperText: 'Text box, dropdown, yes/no, date, etc.',
                        ),
                        items: [
                          for (final t in FieldType.values)
                            DropdownMenuItem(
                              value: t,
                              child: Text(t.label),
                            ),
                        ],
                        onChanged: isEdit
                            ? null
                            : (v) {
                                if (v == null) return;
                                setModalState(() => type = v);
                              },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Required on sell form'),
                        subtitle: const Text(
                          'Seller must fill this before publishing',
                        ),
                        value: required,
                        onChanged: (v) => setModalState(() => required = v),
                      ),
                      TextFormField(
                        controller: placeholderCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Placeholder hint (optional)',
                          hintText: 'e.g. Apple, Samsung',
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (needsOptions) ...[
                        TextFormField(
                          controller: optionsCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Choices for the seller *',
                            hintText: 'Yes, No',
                            helperText: 'Comma-separated options in the dropdown/radio',
                          ),
                          validator: (v) {
                            if (!needsOptions) return null;
                            if (v == null || v.trim().isEmpty) {
                              return 'Add at least one choice';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (!isEdit) ...[
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.18),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'When should this field appear?',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Use this for follow-up questions. Example: show “Warranty expiry” only after the seller answers “Under Warranty” with “Yes”.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 14),
                              DropdownButtonFormField<String?>(
                                // ignore: deprecated_member_use
                                value: dependsOnKey,
                                decoration: const InputDecoration(
                                  labelText: 'Only show after this question',
                                  helperText:
                                      'Pick another field, or leave as Always show',
                                ),
                                items: [
                                  const DropdownMenuItem<String?>(
                                    value: null,
                                    child: Text('Always show (no condition)'),
                                  ),
                                  for (final f in parentChoices)
                                    DropdownMenuItem<String?>(
                                      value: f.fieldKey,
                                      child: Text('${f.label}  (${f.fieldKey})'),
                                    ),
                                ],
                                onChanged: (v) {
                                  setModalState(() {
                                    dependsOnKey = v;
                                    dependsOnValue = null;
                                  });
                                },
                              ),
                              if (dependsOnKey != null) ...[
                                const SizedBox(height: 12),
                                if (useOptionPicker)
                                  DropdownButtonFormField<String>(
                                    // ignore: deprecated_member_use
                                    value: parentOptions
                                            .any((o) => o.value == dependsOnValue)
                                        ? dependsOnValue
                                        : null,
                                    decoration: InputDecoration(
                                      labelText:
                                          '…and seller answered this with *',
                                      helperText:
                                          'Choices from “${parentField!.label}”',
                                    ),
                                    items: [
                                      for (final o in parentOptions)
                                        DropdownMenuItem(
                                          value: o.value,
                                          child: Text(o.label),
                                        ),
                                    ],
                                    onChanged: (v) => setModalState(
                                      () => dependsOnValue = v,
                                    ),
                                    validator: (v) => v == null || v.isEmpty
                                        ? 'Pick the answer that unlocks this field'
                                        : null,
                                  )
                                else
                                  TextFormField(
                                    initialValue: dependsOnValue,
                                    decoration: InputDecoration(
                                      labelText:
                                          '…and seller answered this with *',
                                      hintText: 'Yes',
                                      helperText: parentField == null
                                          ? 'Type the exact answer value'
                                          : 'Type the exact answer for “${parentField.label}”',
                                    ),
                                    onChanged: (v) => dependsOnValue = v,
                                    validator: (v) {
                                      if (dependsOnKey == null) return null;
                                      if (v == null || v.trim().isEmpty) {
                                        return 'Enter the answer that unlocks this field';
                                      }
                                      return null;
                                    },
                                  ),
                                const SizedBox(height: 12),
                                Text(
                                  dependsOnValue == null ||
                                          dependsOnValue!.trim().isEmpty
                                      ? 'Pick an answer above to finish the rule.'
                                      : 'Result: this field appears only when the seller sets “${parentField?.label ?? dependsOnKey}” to “$dependsOnValue”.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.primary,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      FilledButton(
                        onPressed: () {
                          if (formKey.currentState?.validate() != true) return;
                          Navigator.pop(ctx, true);
                        },
                        child: Text(isEdit ? 'Save' : 'Create'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    if (saved != true) return;

    List<FieldOption>? options;
    final needsOptions = type == FieldType.select ||
        type == FieldType.radio ||
        type == FieldType.multiSelect;
    if (needsOptions) {
      options = optionsCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .map((s) => FieldOption(label: s, value: s))
          .toList();
    }

    try {
      final actions = ref.read(adminFieldActionsProvider);
      if (isEdit) {
        await actions.update(
          categoryId,
          existing.id,
          label: labelCtrl.text.trim(),
          required: required,
          placeholder: placeholderCtrl.text.trim().isEmpty
              ? null
              : placeholderCtrl.text.trim(),
        );
      } else {
        final nextOrder = siblingFields.isEmpty
            ? 0
            : siblingFields
                    .map((f) => f.displayOrder)
                    .reduce((a, b) => a > b ? a : b) +
                1;

        await actions.create(
          categoryId,
          fieldKey: keyCtrl.text.trim(),
          label: labelCtrl.text.trim(),
          type: type,
          required: required,
          placeholder: placeholderCtrl.text.trim().isEmpty
              ? null
              : placeholderCtrl.text.trim(),
          options: options,
          displayOrder: nextOrder,
          dependsOnFieldKey: dependsOnKey,
          dependsOnValue: dependsOnKey == null
              ? null
              : dependsOnValue?.trim().isEmpty == true
                  ? null
                  : dependsOnValue?.trim(),
        );
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEdit ? 'Field updated' : 'Field created')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_msg(e))),
      );
    }
  }

  Future<void> _confirmDeactivate(
    BuildContext context,
    WidgetRef ref,
    FieldDefinition field,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Deactivate field?'),
        content: Text(
          '“${field.label}” (${field.fieldKey}) will be hidden from the sell form, '
          'but stay listed here under Inactive until you delete it permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    try {
      await ref
          .read(adminFieldActionsProvider)
          .softDelete(categoryId, field.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('“${field.label}” deactivated'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () async {
              try {
                await ref
                    .read(adminFieldActionsProvider)
                    .reactivate(categoryId, field.id);
              } catch (_) {}
            },
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_msg(e))),
      );
    }
  }

  Future<void> _confirmHardDelete(
    BuildContext context,
    WidgetRef ref,
    FieldDefinition field,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete permanently?'),
        content: Text(
          'This removes “${field.label}” (${field.fieldKey}) from the database. '
          'You can create a new field with the same key afterward.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete permanently'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    try {
      await ref
          .read(adminFieldActionsProvider)
          .hardDelete(categoryId, field.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Field deleted permanently')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_msg(e))),
      );
    }
  }

  Future<void> _reactivate(
    BuildContext context,
    WidgetRef ref,
    FieldDefinition field,
  ) async {
    try {
      await ref
          .read(adminFieldActionsProvider)
          .reactivate(categoryId, field.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Field reactivated')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_msg(e))),
      );
    }
  }

  String _msg(Object e) => e is ApiException ? e.message : e.toString();
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.open,
    required this.onToggle,
    this.muted = false,
  });

  final String title;
  final String subtitle;
  final bool open;
  final VoidCallback onToggle;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: muted
                          ? theme.colorScheme.onSurface.withValues(alpha: 0.6)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
            Icon(open ? Icons.expand_less : Icons.expand_more),
          ],
        ),
      ),
    );
  }
}

class _FieldCard extends StatelessWidget {
  const _FieldCard({
    required this.field,
    required this.allFields,
    required this.onEdit,
    this.dragHandle,
    this.onDeactivate,
    this.onReactivate,
    this.onHardDelete,
  });

  final FieldDefinition field;
  final List<FieldDefinition> allFields;
  final VoidCallback onEdit;
  final Widget? dragHandle;
  final VoidCallback? onDeactivate;
  final VoidCallback? onReactivate;
  final VoidCallback? onHardDelete;

  String get _dependencySummary {
    if (!field.hasDependency) return '';
    String? parentLabel;
    for (final f in allFields) {
      if (f.fieldKey == field.dependsOnFieldKey) {
        parentLabel = f.label;
        break;
      }
    }
    return 'Shows only when “${parentLabel ?? field.dependsOnFieldKey}” = “${field.dependsOnValue}”';
  }

  @override
  Widget build(BuildContext context) {
    final inactive = !field.isActive;
    final theme = Theme.of(context);

    return Card(
      color: inactive
          ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
          : null,
      child: ListTile(
        leading: dragHandle,
        title: Row(
          children: [
            Expanded(
              child: Text(
                field.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: inactive
                      ? theme.colorScheme.onSurface.withValues(alpha: 0.55)
                      : null,
                ),
              ),
            ),
            if (inactive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Inactive',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _MetaChip(
                  label: field.type.apiValue,
                  color: _typeColor(field.type, theme),
                ),
                _MetaChip(
                  label: field.required ? 'Required' : 'Optional',
                  color: field.required
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
                if (field.hasDependency)
                  _MetaChip(
                    label: 'Conditional',
                    color: const Color(0xFF8B5E3C),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                'Key: ${field.fieldKey}',
                if (field.hasDependency) _dependencySummary,
                if (inactive) 'Hidden from sell form',
              ].join('\n'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                height: 1.35,
              ),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                onEdit();
              case 'deactivate':
                onDeactivate?.call();
              case 'reactivate':
                onReactivate?.call();
              case 'hardDelete':
                onHardDelete?.call();
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            if (inactive) ...[
              const PopupMenuItem(
                value: 'reactivate',
                child: Text('Reactivate'),
              ),
              const PopupMenuItem(
                value: 'hardDelete',
                child: Text('Delete permanently'),
              ),
            ] else
              const PopupMenuItem(
                value: 'deactivate',
                child: Text('Deactivate'),
              ),
          ],
        ),
        onTap: onEdit,
      ),
    );
  }

  Color _typeColor(FieldType type, ThemeData theme) {
    switch (type) {
      case FieldType.number:
        return const Color(0xFF2F6F4E);
      case FieldType.select:
      case FieldType.radio:
      case FieldType.multiSelect:
        return const Color(0xFF3D5A80);
      case FieldType.boolean:
        return const Color(0xFF8B5E3C);
      case FieldType.date:
        return const Color(0xFF6B4E71);
      case FieldType.textarea:
        return const Color(0xFF4A5568);
      case FieldType.text:
        return theme.colorScheme.primary;
    }
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
