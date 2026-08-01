import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/responsive.dart';
import '../../shared/widgets/async_body.dart';
import 'sell_providers.dart';

class SellCategoryScreen extends ConsumerWidget {
  const SellCategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(categoriesProvider);
    final wide = !Responsive.isCompact(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sell an item')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(categoriesProvider),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(
              child: Text('No categories yet. Create one in Admin first.'),
            );
          }
          return ResponsiveContent(
            maxWidth: Responsive.formMaxWidth(context),
            padding: Responsive.pagePadding(context),
            child: ListView(
              children: [
                Text(
                  'Choose a category',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fields on the next screen come from this category’s configuration.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (!wide || constraints.maxWidth < 520) {
                      return Column(
                        children: [
                          for (final category in categories)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _CategoryTile(
                                name: category.name,
                                description: category.description,
                                onTap: () =>
                                    context.push('/sell/${category.id}'),
                              ),
                            ),
                        ],
                      );
                    }
                    const gap = 12.0;
                    final tileWidth = (constraints.maxWidth - gap) / 2;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final category in categories)
                          SizedBox(
                            width: tileWidth,
                            child: _CategoryTile(
                              name: category.name,
                              description: category.description,
                              onTap: () =>
                                  context.push('/sell/${category.id}'),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.name,
    required this.description,
    required this.onTap,
  });

  final String name;
  final String? description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: description != null ? Text(description!) : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
