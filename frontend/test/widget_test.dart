import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/theme.dart';
import 'package:frontend/features/home/home_screen.dart';
import 'package:frontend/shared/models/listing.dart';
import 'package:frontend/shared/repositories/listing_repository.dart';
import 'package:go_router/go_router.dart';

class _FakeListingRepository extends ListingRepository {
  _FakeListingRepository() : super(Dio());

  @override
  Future<PaginatedListings> list({
    int page = 1,
    int pageSize = 12,
    String? categoryId,
    String? search,
  }) async {
    return const PaginatedListings(
      data: [],
      page: 1,
      pageSize: 12,
      totalPages: 0,
    );
  }
}

void main() {
  testWidgets('Home shell shows Circle title', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWithValue(_FakeListingRepository()),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Circle'), findsOneWidget);
    expect(find.text('Sell'), findsOneWidget);
  });
}
