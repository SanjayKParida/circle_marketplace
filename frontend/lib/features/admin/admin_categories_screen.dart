import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/responsive.dart';
import '../../core/network/api_exception.dart';
import '../../shared/models/category.dart';
import '../../shared/repositories/category_repository.dart';
import '../../shared/widgets/async_body.dart';
import 'admin_providers.dart';
import 'admin_stats_providers.dart';

class AdminCategoriesScreen extends ConsumerWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminCategoriesProvider);
    final statsAsync = ref.watch(adminStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin · Categories')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () {
            ref.invalidate(adminCategoriesProvider);
            ref.invalidate(adminStatsProvider);
          },
        ),
        data: (categories) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(adminCategoriesProvider);
              ref.invalidate(adminStatsProvider);
              await ref.read(adminCategoriesProvider.future);
            },
            child: ResponsiveContent(
              maxWidth: Responsive.contentMaxWidth(context),
              padding: Responsive.pagePadding(context, bottom: 100),
              child: ListView(
                children: [
                  statsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (stats) => _StatsStrip(stats: stats),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Categories',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  if (categories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: Text('No categories yet.')),
                    )
                  else
                    for (final c in categories) ...[
                      Card(
                        child: ListTile(
                          title: Text(
                            c.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(c.slug),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'fields') {
                                context
                                    .push('/admin/categories/${c.id}/fields');
                              } else if (value == 'duplicate') {
                                await _duplicateCategory(context, ref, c);
                              } else if (value == 'delete') {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Deactivate category?'),
                                    content: Text(
                                      'Soft-delete “${c.name}”. Existing listings stay, but it won’t appear for new sells.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Deactivate'),
                                      ),
                                    ],
                                  ),
                                );
                                if (ok != true) return;
                                try {
                                  await ref
                                      .read(adminCategoryActionsProvider)
                                      .softDelete(c.id);
                                  ref.invalidate(adminStatsProvider);
                                } catch (e) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(_msg(e))),
                                  );
                                }
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'fields',
                                child: Text('Manage fields'),
                              ),
                              PopupMenuItem(
                                value: 'duplicate',
                                child: Text('Duplicate category'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Deactivate'),
                              ),
                            ],
                          ),
                          onTap: () =>
                              context.push('/admin/categories/${c.id}/fields'),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('New category'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name *'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() != true) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    if (created != true) return;
    try {
      await ref.read(adminCategoryActionsProvider).create(
            name: nameCtrl.text.trim(),
            description: descCtrl.text.trim().isEmpty
                ? null
                : descCtrl.text.trim(),
          );
      ref.invalidate(adminStatsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category created')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_msg(e))),
      );
    }
  }

  Future<void> _duplicateCategory(
    BuildContext context,
    WidgetRef ref,
    Category source,
  ) async {
    final nameCtrl = TextEditingController(text: '${source.name} Copy');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Duplicate category'),
        content: TextFormField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'New category name *',
            helperText: 'All active fields will be copied',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Duplicate'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) return;

    try {
      // Need full field list — fetch detail if list item has none.
      final detailed = source.fields.isEmpty
          ? await ref.read(categoryRepositoryProvider).getById(source.id)
          : source;
      final created = await ref.read(adminCategoryActionsProvider).duplicate(
            source: detailed,
            newName: name,
          );
      ref.invalidate(adminStatsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Duplicated as “${created.name}”')),
      );
      context.push('/admin/categories/${created.id}/fields');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_msg(e))),
      );
    }
  }

  String _msg(Object e) => e is ApiException ? e.message : e.toString();
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Categories', stats.categories),
      ('Fields', stats.fields),
      ('Listings', stats.listings),
      ('Drafts', stats.drafts),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth < 420
            ? 2
            : constraints.maxWidth < 700
                ? 4
                : 4;
        final gap = 8.0;
        final width = (constraints.maxWidth - gap * (cols - 1)) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _StatCard(label: item.$1, value: item.$2),
              ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(
              '$value',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
