/// Product variant as exposed on the Admin surface
/// (`GET /admin/products` nested `variants`).
///
/// Live wire shape (backend 2.21, vérifié) : seuls `id`, `title`, `sku`,
/// `manage_inventory`, `allow_backorder`, `variant_rank` sont renvoyés.
/// Seul `id` est exigé — le reste retombe sur `null`.
class AdminProductVariant {
  const AdminProductVariant({
    required this.id,
    this.title,
    this.sku,
    this.ean,
    this.upc,
    this.barcode,
    this.thumbnail,
    this.manageInventory,
    this.allowBackorder,
    this.variantRank,
    this.weight,
    this.productId,
  });

  final String id;
  final String? title;
  final String? sku;
  final String? ean;
  final String? upc;
  final String? barcode;
  final String? thumbnail;
  final bool? manageInventory;
  final bool? allowBackorder;
  final int? variantRank;
  final num? weight;

  /// Renvoyé seulement par certaines routes (`GET /vendor/...`,
  /// `GET /admin/product-variants`) — absent de `GET /admin/products`.
  final String? productId;

  factory AdminProductVariant.fromJson(Map<String, dynamic> json) {
    return AdminProductVariant(
      id: json['id'] as String,
      title: json['title'] as String?,
      sku: json['sku'] as String?,
      ean: json['ean'] as String?,
      upc: json['upc'] as String?,
      barcode: json['barcode'] as String?,
      thumbnail: json['thumbnail'] as String?,
      manageInventory: json['manage_inventory'] as bool?,
      allowBackorder: json['allow_backorder'] as bool?,
      variantRank: (json['variant_rank'] as num?)?.toInt(),
      weight: json['weight'] as num?,
      productId: json['product_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (title != null) 'title': title,
      if (sku != null) 'sku': sku,
      if (ean != null) 'ean': ean,
      if (upc != null) 'upc': upc,
      if (barcode != null) 'barcode': barcode,
      if (thumbnail != null) 'thumbnail': thumbnail,
      if (manageInventory != null) 'manage_inventory': manageInventory,
      if (allowBackorder != null) 'allow_backorder': allowBackorder,
      if (variantRank != null) 'variant_rank': variantRank,
      if (weight != null) 'weight': weight,
      if (productId != null) 'product_id': productId,
    };
  }
}

/// Product category as nested in admin product payloads.
///
/// Live wire shape : `{id, name, handle}` — pas de `is_internal` /
/// `is_active` (requis par l'ancien client medusa_js_dart, d'où son
/// plantage). Seul `id` est exigé.
class AdminProductCategory {
  const AdminProductCategory({required this.id, this.name, this.handle});

  final String id;
  final String? name;
  final String? handle;

  factory AdminProductCategory.fromJson(Map<String, dynamic> json) {
    return AdminProductCategory(
      id: json['id'] as String,
      name: json['name'] as String?,
      handle: json['handle'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (name != null) 'name': name,
      if (handle != null) 'handle': handle,
    };
  }
}

/// Sales channel nested in admin product payloads (`sales_channels[]`).
///
/// Seuls `id` et `name` sont lus par l'app.
class AdminSalesChannel {
  const AdminSalesChannel({required this.id, this.name});

  final String id;
  final String? name;

  factory AdminSalesChannel.fromJson(Map<String, dynamic> json) {
    return AdminSalesChannel(
      id: json['id'] as String,
      name: json['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, if (name != null) 'name': name};
  }
}

/// Collection nested in admin product payloads (`collection`).
class AdminProductCollection {
  const AdminProductCollection({required this.id, this.title, this.handle});

  final String id;
  final String? title;
  final String? handle;

  factory AdminProductCollection.fromJson(Map<String, dynamic> json) {
    return AdminProductCollection(
      id: json['id'] as String,
      title: json['title'] as String?,
      handle: json['handle'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (title != null) 'title': title,
      if (handle != null) 'handle': handle,
    };
  }
}

/// Product as exposed on the Admin surface (`GET /admin/products`).
///
/// Seul `id` est exigé — sélections `fields` partielles et réponses
/// réduites du backend retombent sur des défauts neutres. Les champs
/// inconnus (ex. `scoped_attributes`, `product_attribute_values`,
/// `attributes`) sont ignorés au décodage.
class AdminProduct {
  const AdminProduct({
    required this.id,
    this.title = '',
    this.handle = '',
    this.status = '',
    this.subtitle,
    this.description,
    this.thumbnail,
    this.isGiftcard,
    this.discountable,
    this.externalId,
    this.typeId,
    this.collectionId,
    this.weight,
    this.length,
    this.height,
    this.width,
    this.hsCode,
    this.midCode,
    this.originCountry,
    this.material,
    this.images = const [],
    this.variants = const [],
    this.categories = const [],
    this.salesChannels = const [],
    this.collection,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String handle;
  final String status;
  final String? subtitle;
  final String? description;
  final String? thumbnail;
  final bool? isGiftcard;
  final bool? discountable;
  final String? externalId;
  final String? typeId;
  final String? collectionId;

  /// Dimensions/poids : le backend renvoie des nombres — `num?`, jamais
  /// `String?` (c'était un autre plantage de l'ancien client).
  final num? weight;
  final num? length;
  final num? height;
  final num? width;
  final String? hsCode;
  final String? midCode;
  final String? originCountry;
  final String? material;
  final List<String> images;
  final List<AdminProductVariant> variants;

  /// `categories[]` (id/name/handle).
  final List<AdminProductCategory> categories;

  /// `sales_channels[]` — lu par les lignes de price lists.
  final List<AdminSalesChannel> salesChannels;

  /// `collection` — `title` lu par les lignes de price lists.
  final AdminProductCollection? collection;

  final String? createdAt;
  final String? updatedAt;

  factory AdminProduct.fromJson(Map<String, dynamic> json) {
    final rawVariants = json['variants'];
    final rawCategories = json['categories'];
    final rawSalesChannels = json['sales_channels'];
    final rawCollection = json['collection'];
    final rawImages = json['images'];
    return AdminProduct(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      handle: json['handle'] as String? ?? '',
      status: json['status'] as String? ?? '',
      subtitle: json['subtitle'] as String?,
      description: json['description'] as String?,
      thumbnail: json['thumbnail'] as String?,
      isGiftcard: json['is_giftcard'] as bool?,
      discountable: json['discountable'] as bool?,
      externalId: json['external_id'] as String?,
      typeId: json['type_id'] as String?,
      collectionId: json['collection_id'] as String?,
      weight: json['weight'] as num?,
      length: json['length'] as num?,
      height: json['height'] as num?,
      width: json['width'] as num?,
      hsCode: json['hs_code'] as String?,
      midCode: json['mid_code'] as String?,
      originCountry: json['origin_country'] as String?,
      material: json['material'] as String?,
      images: rawImages is List
          ? rawImages.whereType<String>().toList()
          : const [],
      variants: rawVariants is List
          ? rawVariants
                .whereType<Map<String, dynamic>>()
                .where((m) => m['id'] is String)
                .map(AdminProductVariant.fromJson)
                .toList()
          : const [],
      categories: rawCategories is List
          ? rawCategories
                .whereType<Map<String, dynamic>>()
                .where((m) => m['id'] is String)
                .map(AdminProductCategory.fromJson)
                .toList()
          : const [],
      salesChannels: rawSalesChannels is List
          ? rawSalesChannels
                .whereType<Map<String, dynamic>>()
                .where((m) => m['id'] is String)
                .map(AdminSalesChannel.fromJson)
                .toList()
          : const [],
      collection: rawCollection is Map<String, dynamic> &&
              rawCollection['id'] is String
          ? AdminProductCollection.fromJson(rawCollection)
          : null,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'handle': handle,
      'status': status,
      if (subtitle != null) 'subtitle': subtitle,
      if (description != null) 'description': description,
      if (thumbnail != null) 'thumbnail': thumbnail,
      if (isGiftcard != null) 'is_giftcard': isGiftcard,
      if (discountable != null) 'discountable': discountable,
      if (externalId != null) 'external_id': externalId,
      if (typeId != null) 'type_id': typeId,
      if (collectionId != null) 'collection_id': collectionId,
      if (weight != null) 'weight': weight,
      if (length != null) 'length': length,
      if (height != null) 'height': height,
      if (width != null) 'width': width,
      if (hsCode != null) 'hs_code': hsCode,
      if (midCode != null) 'mid_code': midCode,
      if (originCountry != null) 'origin_country': originCountry,
      if (material != null) 'material': material,
      'images': images,
      'variants': variants.map((v) => v.toJson()).toList(),
      'categories': categories.map((c) => c.toJson()).toList(),
      'sales_channels': salesChannels.map((s) => s.toJson()).toList(),
      if (collection != null) 'collection': collection!.toJson(),
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }
}
