import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/admin/admin_categories_screen.dart';
import '../features/admin/admin_fields_screen.dart';
import '../features/admin/seller_preview_screen.dart';
import '../features/home/home_screen.dart';
import '../features/listing_detail/listing_detail_screen.dart';
import '../features/sell/sell_category_screen.dart';
import '../features/sell/sell_form_screen.dart';
import '../shared/models/sell_prefill.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/sell',
      name: 'sell',
      builder: (context, state) => const SellCategoryScreen(),
    ),
    GoRoute(
      path: '/sell/:categoryId',
      name: 'sellForm',
      builder: (context, state) {
        final categoryId = state.pathParameters['categoryId']!;
        final prefill = state.extra is SellPrefill
            ? state.extra as SellPrefill
            : null;
        return SellFormScreen(categoryId: categoryId, prefill: prefill);
      },
    ),
    GoRoute(
      path: '/listings/:id',
      name: 'listingDetail',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ListingDetailScreen(listingId: id);
      },
    ),
    GoRoute(
      path: '/admin',
      name: 'admin',
      builder: (context, state) => const AdminCategoriesScreen(),
    ),
    GoRoute(
      path: '/admin/categories/:categoryId/fields',
      name: 'adminFields',
      builder: (context, state) {
        final categoryId = state.pathParameters['categoryId']!;
        return AdminFieldsScreen(categoryId: categoryId);
      },
    ),
    GoRoute(
      path: '/admin/categories/:categoryId/preview',
      name: 'sellerPreview',
      builder: (context, state) {
        final categoryId = state.pathParameters['categoryId']!;
        return SellerPreviewScreen(categoryId: categoryId);
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Not found')),
    body: Center(child: Text(state.error?.toString() ?? 'Page not found')),
  ),
);
