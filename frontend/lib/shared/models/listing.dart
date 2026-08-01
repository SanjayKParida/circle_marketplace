class ListingImage {
  const ListingImage({
    required this.id,
    required this.listingId,
    required this.url,
    required this.displayOrder,
  });

  final String id;
  final String listingId;
  final String url;
  final int displayOrder;

  factory ListingImage.fromJson(Map<String, dynamic> json) {
    return ListingImage(
      id: json['id'] as String,
      listingId: json['listingId'] as String,
      url: json['url'] as String,
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
    );
  }
}

class ListingCategoryRef {
  const ListingCategoryRef({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;
  final String name;
  final String slug;

  factory ListingCategoryRef.fromJson(Map<String, dynamic> json) {
    return ListingCategoryRef(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
    );
  }
}

/// Enriched field value from GET /api/listings/:id
class EnrichedFieldValue {
  const EnrichedFieldValue({
    required this.value,
    required this.label,
    required this.type,
  });

  final dynamic value;
  final String label;
  final String type;

  factory EnrichedFieldValue.fromJson(Map<String, dynamic> json) {
    return EnrichedFieldValue(
      value: json['value'],
      label: json['label']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
    );
  }

  String get displayValue {
    if (value == null) return '—';
    if (value is bool) return value == true ? 'Yes' : 'No';
    if (value is List) return value.map((e) => e.toString()).join(', ');
    return value.toString();
  }
}

class Listing {
  const Listing({
    required this.id,
    required this.categoryId,
    this.sellerName,
    required this.title,
    this.description,
    required this.price,
    required this.condition,
    required this.status,
    required this.fieldValues,
    required this.createdAt,
    this.category,
    this.images = const [],
    this.enrichedFieldValues = const {},
  });

  final String id;
  final String categoryId;
  final String? sellerName;
  final String title;
  final String? description;
  final double price;
  final String condition;
  final String status;
  final Map<String, dynamic> fieldValues;
  final DateTime createdAt;
  final ListingCategoryRef? category;
  final List<ListingImage> images;
  final Map<String, EnrichedFieldValue> enrichedFieldValues;

  String? get thumbnailUrl =>
      images.isNotEmpty ? images.first.url : null;

  String get formattedPrice {
    final whole = price == price.roundToDouble();
    return whole ? '₹${price.toStringAsFixed(0)}' : '₹${price.toStringAsFixed(2)}';
  }

  factory Listing.fromJson(Map<String, dynamic> json, {bool enriched = false}) {
    final rawImages = json['images'];
    final categoryJson = json['category'];
    final rawFieldValues = json['fieldValues'];

    Map<String, dynamic> flatValues = {};
    Map<String, EnrichedFieldValue> enrichedMap = {};

    if (enriched && rawFieldValues is Map<String, dynamic>) {
      for (final entry in rawFieldValues.entries) {
        if (entry.value is Map<String, dynamic>) {
          final e = EnrichedFieldValue.fromJson(
            entry.value as Map<String, dynamic>,
          );
          enrichedMap[entry.key] = e;
          flatValues[entry.key] = e.value;
        } else {
          flatValues[entry.key] = entry.value;
        }
      }
    } else if (rawFieldValues is Map<String, dynamic>) {
      flatValues = Map<String, dynamic>.from(rawFieldValues);
    }

    return Listing(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      sellerName: json['sellerName'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      price: _parsePrice(json['price']),
      condition: json['condition'] as String? ?? '',
      status: json['status'] as String? ?? 'PUBLISHED',
      fieldValues: flatValues,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      category: categoryJson is Map<String, dynamic>
          ? ListingCategoryRef.fromJson(categoryJson)
          : null,
      images: rawImages is List
          ? rawImages
                .whereType<Map<String, dynamic>>()
                .map(ListingImage.fromJson)
                .toList()
          : const [],
      enrichedFieldValues: enrichedMap,
    );
  }

  static double _parsePrice(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

class PaginatedListings {
  const PaginatedListings({
    required this.data,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.totalPages,
  });

  final List<Listing> data;
  final int page;
  final int pageSize;
  final int total;
  final int totalPages;

  factory PaginatedListings.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    return PaginatedListings(
      data: data is List
          ? data
                .whereType<Map<String, dynamic>>()
                .map((e) => Listing.fromJson(e))
                .toList()
          : const [],
      page: (meta['page'] as num?)?.toInt() ?? 1,
      pageSize: (meta['pageSize'] as num?)?.toInt() ?? 12,
      total: (meta['total'] as num?)?.toInt() ?? 0,
      totalPages: (meta['totalPages'] as num?)?.toInt() ?? 0,
    );
  }
}
