import '../admin_product.dart';

/// Response of `GET /admin/products`.
///
/// Enveloppe vérifiée en live : `{products, count, offset, limit}`.
class AdminProductListRes {
  const AdminProductListRes({
    required this.products,
    required this.count,
    required this.offset,
    required this.limit,
  });

  final List<AdminProduct> products;
  final int count;
  final int offset;
  final int limit;

  factory AdminProductListRes.fromJson(Map<String, dynamic> json) {
    final raw = json['products'];
    return AdminProductListRes(
      products: raw is List
          ? raw
                .whereType<Map<String, dynamic>>()
                .where((m) => m['id'] is String)
                .map(AdminProduct.fromJson)
                .toList()
          : const [],
      count: (json['count'] as num?)?.toInt() ?? 0,
      offset: (json['offset'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'products': products.map((p) => p.toJson()).toList(),
      'count': count,
      'offset': offset,
      'limit': limit,
    };
  }
}

/// Response wrapping one `product` (`GET /admin/products/:id`).
class AdminProductRes {
  const AdminProductRes({required this.product});

  final AdminProduct product;

  factory AdminProductRes.fromJson(Map<String, dynamic> json) {
    return AdminProductRes(
      product: AdminProduct.fromJson(
        json['product'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() => {'product': product.toJson()};
}
