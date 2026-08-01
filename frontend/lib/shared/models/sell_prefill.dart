import 'listing.dart';

/// Prefill payload for sell form (duplicate listing / resume draft).
class SellPrefill {
  const SellPrefill({
    this.title = '',
    this.description = '',
    this.price = '',
    this.condition = 'Good',
    this.sellerName = '',
    this.imageUrl = '',
    this.fieldValues = const {},
    this.fromDraft = false,
    this.fromDuplicate = false,
  });

  final String title;
  final String description;
  final String price;
  final String condition;
  final String sellerName;
  final String imageUrl;
  final Map<String, dynamic> fieldValues;
  final bool fromDraft;
  final bool fromDuplicate;

  factory SellPrefill.fromListing(Listing listing) {
    return SellPrefill(
      title: listing.title,
      description: listing.description ?? '',
      price: listing.price == listing.price.roundToDouble()
          ? listing.price.toStringAsFixed(0)
          : listing.price.toString(),
      condition: listing.condition,
      sellerName: listing.sellerName ?? '',
      imageUrl: listing.thumbnailUrl ?? '',
      fieldValues: Map<String, dynamic>.from(listing.fieldValues),
      fromDuplicate: true,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'price': price,
        'condition': condition,
        'sellerName': sellerName,
        'imageUrl': imageUrl,
        'fieldValues': fieldValues,
      };

  factory SellPrefill.fromJson(Map<String, dynamic> json) {
    final fv = json['fieldValues'];
    return SellPrefill(
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: json['price']?.toString() ?? '',
      condition: json['condition']?.toString() ?? 'Good',
      sellerName: json['sellerName']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      fieldValues: fv is Map
          ? Map<String, dynamic>.from(fv)
          : const <String, dynamic>{},
      fromDraft: true,
    );
  }

  bool get isEmpty =>
      title.trim().isEmpty &&
      description.trim().isEmpty &&
      price.trim().isEmpty &&
      sellerName.trim().isEmpty &&
      imageUrl.trim().isEmpty &&
      fieldValues.isEmpty;

  bool get hasContent => !isEmpty;
}
