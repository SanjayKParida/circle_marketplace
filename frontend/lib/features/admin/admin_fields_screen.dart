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

class AdminFieldsScreen extends ConsumerWidget {
  const AdminFieldsScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

          final active = fields.where((f) => f.isActive).toList();
          final inactive = fields.where((f) => !f.isActive).toList();

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(pad.left, pad.top, pad.right, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Drag to change order. Seller Preview and Sell use this order.',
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
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                  if (active.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: pad.left,
                          vertical: 8,
                        ),
                        child: const Text('No active fields.'),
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
                            await ref.read(adminFieldActionsProvider).reorder(
                                  categoryId,
                                  next.map((f) => f.id).toList(),
                                );
                            ref.invalidate(adminStatsProvider);
                          } catch (e) {
                            if (!context.mounted) return;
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
                              dragHandle: ReorderableDragStartListener(
                                index: index,
                                child: const Icon(Icons.drag_handle),
                              ),
                              onEdit: () =>
                                  _openFieldEditor(context, ref, existing: f),
                              onDeactivate: () =>
                                  _confirmDeactivate(context, ref, f),
                            ),
                          );
                        },
                      ),
                    ),
                  if (inactive.isNotEmpty)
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
                            Text(
                              'Inactive',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.6),
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Hidden from the sell form. Reactivate or delete permanently.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.5),
                                  ),
                        ),
                        const SizedBox(height: 8),
                            for (final f in inactive) ...[
                              _FieldCard(
                                field: f,
                                onEdit: () =>
                                    _openFieldEditor(context, ref, existing: f),
                                onReactivate: () =>
                                    _reactivate(context, ref, f),
                                onHardDelete: () =>
                                    _confirmHardDelete(context, ref, f),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                    )
                  else
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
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
    final orderCtrl = TextEditingController(
      text: existing?.displayOrder.toString() ?? '0',
    );
    final dependsKeyCtrl =
        TextEditingController(text: existing?.dependsOnFieldKey ?? '');
    final dependsValueCtrl =
        TextEditingController(text: existing?.dependsOnValue ?? '');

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
              final needsOptions = type == FieldType.select ||
                  type == FieldType.radio ||
                  type == FieldType.multiSelect;

              return Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isEdit ? 'Edit field' : 'New field',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: keyCtrl,
                        enabled: !isEdit,
                        decoration: const InputDecoration(
                          labelText: 'Field key *',
                          hintText: 'battery_health',
                        ),
                        validator: (v) {
                          if (isEdit) return null;
                          if (v == null || v.trim().isEmpty) return 'Required';
                          if (!RegExp(r'^[a-z][a-z0-9_-]*$').hasMatch(v.trim())) {
                            return 'Use slug-like key (lowercase)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: labelCtrl,
                        decoration: const InputDecoration(labelText: 'Label *'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<FieldType>(
                        // ignore: deprecated_member_use
                        value: type,
                        decoration: const InputDecoration(labelText: 'Type'),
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
                        title: const Text('Required'),
                        value: required,
                        onChanged: (v) => setModalState(() => required = v),
                      ),
                      TextFormField(
                        controller: placeholderCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Placeholder'),
                      ),
                      const SizedBox(height: 12),
                      if (needsOptions) ...[
                        TextFormField(
                          controller: optionsCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Options (comma-separated) *',
                            hintText: '64GB, 128GB, 256GB',
                          ),
                          validator: (v) {
                            if (!needsOptions) return null;
                            if (v == null || v.trim().isEmpty) {
                              return 'Options required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: orderCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Display order'),
                      ),
                      const SizedBox(height: 12),
                      if (!isEdit) ...[
                        TextFormField(
                          controller: dependsKeyCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Depends on field key (optional)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: dependsValueCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Depends on value',
                          ),
                        ),
                        const SizedBox(height: 12),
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
          displayOrder: int.tryParse(orderCtrl.text.trim()),
        );
      } else {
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
          displayOrder: int.tryParse(orderCtrl.text.trim()),
          dependsOnFieldKey: dependsKeyCtrl.text.trim().isEmpty
              ? null
              : dependsKeyCtrl.text.trim(),
          dependsOnValue: dependsValueCtrl.text.trim().isEmpty
              ? null
              : dependsValueCtrl.text.trim(),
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
        const SnackBar(content: Text('Field deactivated')),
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

class _FieldCard extends StatelessWidget {
  const _FieldCard({
    required this.field,
    required this.onEdit,
    this.dragHandle,
    this.onDeactivate,
    this.onReactivate,
    this.onHardDelete,
  });

  final FieldDefinition field;
  final VoidCallback onEdit;
  final Widget? dragHandle;
  final VoidCallback? onDeactivate;
  final VoidCallback? onReactivate;
  final VoidCallback? onHardDelete;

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
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                field.fieldKey,
                if (field.hasDependency)
                  'depends on ${field.dependsOnFieldKey}=${field.dependsOnValue}',
                if (inactive) 'not shown on sell form',
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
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
