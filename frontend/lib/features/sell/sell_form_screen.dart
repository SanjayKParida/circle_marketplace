import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/responsive.dart';
import '../../core/network/api_exception.dart';
import '../../features/home/home_providers.dart';
import '../../shared/dynamic_form/dynamic_fields_form.dart';
import '../../shared/widgets/async_body.dart';
import 'sell_form_providers.dart';

class SellFormScreen extends ConsumerWidget {
  const SellFormScreen({super.key, required this.categoryId});

  final String categoryId;

  static const _conditions = [
    'New',
    'Like New',
    'Good',
    'Fair',
    'For Parts',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sellFormProvider(categoryId));
    final notifier = ref.read(sellFormProvider(categoryId).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.categoryName.isEmpty ? 'New listing' : state.categoryName,
        ),
      ),
      body: AsyncBody(
        isLoading: state.isLoadingFields,
        error: state.fields.isEmpty ? state.error : null,
        onRetry: () => ref.invalidate(sellFormProvider(categoryId)),
        child: ResponsiveContent(
          maxWidth: Responsive.formMaxWidth(context),
          padding: Responsive.pagePadding(context, bottom: 32),
          child: ListView(
            children: [
              Text(
                'Listing details',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: state.title,
                decoration: InputDecoration(
                  labelText: 'Title *',
                  errorText: state.showErrors && state.title.trim().isEmpty
                      ? 'Title is required'
                      : null,
                ),
                onChanged: notifier.setTitle,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: state.description,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                ),
                onChanged: notifier.setDescription,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final sideBySide = constraints.maxWidth >= 480;
                  final priceField = TextFormField(
                    initialValue: state.price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Price (₹) *',
                      errorText: state.showErrors &&
                              double.tryParse(state.price.trim()) == null
                          ? 'Enter a valid price'
                          : null,
                    ),
                    onChanged: notifier.setPrice,
                  );
                  final conditionField = DropdownButtonFormField<String>(
                    // ignore: deprecated_member_use
                    value: _conditions.contains(state.condition)
                        ? state.condition
                        : 'Good',
                    decoration: const InputDecoration(labelText: 'Condition *'),
                    items: [
                      for (final c in _conditions)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) {
                      if (v != null) notifier.setCondition(v);
                    },
                  );

                  if (!sideBySide) {
                    return Column(
                      children: [
                        priceField,
                        const SizedBox(height: 12),
                        conditionField,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: priceField),
                      const SizedBox(width: 12),
                      Expanded(child: conditionField),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: state.sellerName,
                decoration: const InputDecoration(labelText: 'Seller name'),
                onChanged: notifier.setSellerName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: state.imageUrl,
                decoration: const InputDecoration(
                  labelText: 'Image URL (optional)',
                  hintText: 'https://…',
                ),
                onChanged: notifier.setImageUrl,
              ),
              const SizedBox(height: 24),
              Text(
                'Category fields',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'These inputs are loaded from the category configuration.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.55),
                    ),
              ),
              const SizedBox(height: 12),
              if (state.fields.isEmpty)
                Text(
                  'No fields configured for this category.',
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else
                DynamicFieldsForm(
                  fields: state.fields,
                  values: state.fieldValues,
                  showErrors: state.showErrors,
                  onChanged: notifier.setFieldValue,
                ),
              if (state.error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMessage(state.error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () async {
                          final id = await notifier.submit(
                            validateDynamic: () =>
                                DynamicFieldsForm.validateAll(
                              state.fields,
                              state.fieldValues,
                            ),
                          );
                          if (id == null || !context.mounted) return;
                          ref.invalidate(homeListingsProvider);
                          context.go('/listings/$id');
                        },
                  child: state.isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Publish listing'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _errorMessage(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }
}
