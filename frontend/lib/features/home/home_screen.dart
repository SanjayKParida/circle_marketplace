import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/responsive.dart';
import '../../shared/widgets/async_body.dart';
import '../../shared/widgets/listing_card.dart';
import 'home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeListingsProvider);
    final columns = Responsive.listingColumns(context);
    final aspect = Responsive.listingAspectRatio(context);
    final maxWidth = Responsive.contentMaxWidth(context);
    final pad = Responsive.pagePadding(context, bottom: 100, top: 8);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Circle'),
        actions: [
          IconButton(
            tooltip: 'Admin',
            onPressed: () => context.push('/admin'),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/sell'),
        icon: const Icon(Icons.add),
        label: const Text('Sell'),
      ),
      body: AsyncBody(
        isLoading: state.isLoading && state.listings.isEmpty,
        error: state.listings.isEmpty ? state.error : null,
        onRetry: () => ref.read(homeListingsProvider.notifier).load(),
        isEmpty: !state.isLoading && state.listings.isEmpty && state.error == null,
        emptyMessage: 'No listings yet.\nTap Sell to create the first one.',
        child: RefreshIndicator(
          onRefresh: () => ref.read(homeListingsProvider.notifier).load(),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
                ref.read(homeListingsProvider.notifier).loadMore();
              }
              return false;
            },
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          pad.left,
                          8,
                          pad.right,
                          4,
                        ),
                        child: Text(
                          'Browse listings',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.55),
                                  ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        pad.left - 4,
                        8,
                        pad.right - 4,
                        pad.bottom,
                      ),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: aspect,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index >= state.listings.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            return ListingCard(
                              listing: state.listings[index],
                            );
                          },
                          childCount: state.listings.length +
                              (state.isLoadingMore ? 1 : 0),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
