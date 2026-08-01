import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/responsive.dart';
import '../../core/network/api_exception.dart';
import '../../features/home/home_providers.dart';
import '../../shared/dynamic_form/dynamic_fields_form.dart';
import '../../shared/models/sell_prefill.dart';
import '../../shared/widgets/async_body.dart';
import 'listing_preview_screen.dart';
import 'sell_form_providers.dart';

class SellFormScreen extends ConsumerStatefulWidget {
  const SellFormScreen({
    super.key,
    required this.categoryId,
    this.prefill,
  });

  final String categoryId;
  final SellPrefill? prefill;

  @override
  ConsumerState<SellFormScreen> createState() => _SellFormScreenState();
}

class _SellFormScreenState extends ConsumerState<SellFormScreen> {
  late final SellFormArgs _args =
      SellFormArgs(widget.categoryId, prefill: widget.prefill);
  bool _draftDialogShown = false;

  static const _conditions = [
    'New',
    'Like New',
    'Good',
    'Fair',
    'For Parts',
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sellFormProvider(_args));
    final notifier = ref.read(sellFormProvider(_args).notifier);

    ref.listen(sellFormProvider(_args), (prev, next) {
      if (!_draftDialogShown &&
          next.draftPromptPending &&
          !next.isLoadingFields) {
        _draftDialogShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _showResumeDraftDialog(notifier);
        });
      }
    });

    final banner = widget.prefill?.fromDuplicate == true
        ? 'Duplicated listing — edit anything, then publish.'
        : null;

    return PopScope(
      canPop: !state.isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard(context);
        if (discard && context.mounted) {
          await notifier.clearDraft();
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            state.categoryName.isEmpty ? 'New listing' : state.categoryName,
          ),
          actions: [
            if (!state.isLoadingFields)
              TextButton(
                onPressed: () => _openPreview(context, state, notifier),
                child: const Text('Preview'),
              ),
          ],
        ),
        body: AsyncBody(
          isLoading: state.isLoadingFields,
          error: state.fields.isEmpty ? state.error : null,
          onRetry: () => ref.invalidate(sellFormProvider(_args)),
          child: ResponsiveContent(
            maxWidth: Responsive.formMaxWidth(context),
            padding: Responsive.pagePadding(context, bottom: 32),
            child: ListView(
              children: [
                if (banner != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(banner),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  'Listing details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                _PrefillTextField(
                  value: state.title,
                  onChanged: notifier.setTitle,
                  decoration: InputDecoration(
                    labelText: 'Title *',
                    errorText: state.showErrors && state.title.trim().isEmpty
                        ? 'Title is required'
                        : null,
                    suffixIcon: state.title.trim().isNotEmpty
                        ? const Icon(Icons.check_circle,
                            color: Color(0xFF2F6F4E), size: 20)
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                _PrefillTextField(
                  value: state.description,
                  onChanged: notifier.setDescription,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final sideBySide = constraints.maxWidth >= 480;
                    final priceOk =
                        double.tryParse(state.price.trim()) != null;
                    final priceField = _PrefillTextField(
                      value: state.price,
                      onChanged: notifier.setPrice,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Price (₹) *',
                        errorText: state.price.trim().isNotEmpty && !priceOk
                            ? 'Enter a valid price'
                            : (state.showErrors && !priceOk
                                ? 'Enter a valid price'
                                : null),
                        suffixIcon: priceOk
                            ? const Icon(Icons.check_circle,
                                color: Color(0xFF2F6F4E), size: 20)
                            : null,
                      ),
                    );
                    final conditionField = DropdownButtonFormField<String>(
                      // ignore: deprecated_member_use
                      value: _conditions.contains(state.condition)
                          ? state.condition
                          : 'Good',
                      decoration:
                          const InputDecoration(labelText: 'Condition *'),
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
                _PrefillTextField(
                  value: state.sellerName,
                  onChanged: notifier.setSellerName,
                  decoration: const InputDecoration(labelText: 'Seller name'),
                ),
                const SizedBox(height: 12),
                _PrefillTextField(
                  value: state.imageUrl,
                  onChanged: notifier.setImageUrl,
                  decoration: const InputDecoration(
                    labelText: 'Image URL (optional)',
                    hintText: 'https://…',
                  ),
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
                  'Generated from category configuration — validates as you type.',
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
                    key: ValueKey('fields-${state.formEpoch}'),
                    fields: state.fields,
                    values: state.fieldValues,
                    showErrors: state.showErrors,
                    liveValidate: true,
                    showBadges: true,
                    onChanged: notifier.setFieldValue,
                  ),
                if (state.error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage(state.error!),
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: state.isSubmitting
                        ? null
                        : () => _openPreview(context, state, notifier),
                    child: const Text('Preview listing'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: state.isSubmitting
                        ? null
                        : () => _publish(context, notifier),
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
      ),
    );
  }

  Future<void> _showResumeDraftDialog(SellFormNotifier notifier) async {
    final resume = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resume draft?'),
        content: const Text(
          'You have an unfinished listing for this category saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Start fresh'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Resume draft'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (resume == true) {
      notifier.resumeDraft();
    } else {
      notifier.discardDraftPrompt();
    }
  }

  Future<bool> _confirmDiscard(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard listing?'),
        content: const Text(
          'You have unsaved changes. Leave this screen and lose your edits?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Continue editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _openPreview(
    BuildContext context,
    SellFormState state,
    SellFormNotifier notifier,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (previewCtx) => ListingPreviewScreen(
          categoryName: state.categoryName,
          prefill: state.asPrefill,
          fields: state.fields,
          isPublishing: false,
          onPublish: () async {
            final id = await _publish(previewCtx, notifier);
            if (id != null && previewCtx.mounted) {
              Navigator.of(previewCtx).pop();
            }
          },
        ),
      ),
    );
  }

  Future<String?> _publish(
    BuildContext context,
    SellFormNotifier notifier,
  ) async {
    final latest = ref.read(sellFormProvider(_args));
    final id = await notifier.submit(
      validateDynamic: () => DynamicFieldsForm.validateAll(
        latest.fields,
        ref.read(sellFormProvider(_args)).fieldValues,
      ),
    );
    if (id == null || !mounted) return null;
    ref.invalidate(homeListingsProvider);
    if (!context.mounted) return id;
    context.go('/listings/$id');
    return id;
  }

  String _errorMessage(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }
}

/// Syncs external prefill/draft values into a TextFormField without focus loss.
class _PrefillTextField extends StatefulWidget {
  const _PrefillTextField({
    required this.value,
    required this.onChanged,
    required this.decoration,
    this.maxLines = 1,
    this.keyboardType,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final InputDecoration decoration;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  State<_PrefillTextField> createState() => _PrefillTextFieldState();
}

class _PrefillTextFieldState extends State<_PrefillTextField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant _PrefillTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text &&
        widget.value != oldWidget.value) {
      _controller.text = widget.value;
      _controller.selection = TextSelection.collapsed(
        offset: widget.value.length,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      maxLines: widget.maxLines,
      keyboardType: widget.keyboardType,
      decoration: widget.decoration,
      onChanged: widget.onChanged,
    );
  }
}
