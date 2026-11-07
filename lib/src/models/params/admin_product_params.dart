import '../pagination_params.dart';

/// Query for `GET /admin/products`.
///
/// Vérifié en live : `status` doit être un tableau
/// (`status[0]=published`) — forme scalaire rejetée (400
/// `Invalid type for field 'status'`).
class AdminListProductsParams extends PaginationParams {
  const AdminListProductsParams({
    super.limit,
    super.offset,
    super.order,
    super.q,
    super.fields,
    this.id,
    this.title,
    this.handle,
    this.status,
    this.collectionId,
    this.typeId,
    this.categoryId,
    this.tagId,
    this.salesChannelId,
    this.priceListId,
  });

  final List<String>? id;
  final String? title;
  final String? handle;
  final List<String>? status;
  final List<String>? collectionId;
  final List<String>? typeId;
  final List<String>? categoryId;
  final List<String>? tagId;
  final List<String>? salesChannelId;

  /// `price_list_id` — filtre standard du validateur admin.
  final List<String>? priceListId;

  @override
  Map<String, dynamic> toQuery() {
    return {
      ...super.toQuery(),
      if (id != null && id!.isNotEmpty) 'id': id!.join(','),
      if (title != null) 'title': title,
      if (handle != null) 'handle': handle,
      if (status != null && status!.isNotEmpty) 'status': status,
      if (collectionId != null && collectionId!.isNotEmpty)
        'collection_id': collectionId!.join(','),
      if (typeId != null && typeId!.isNotEmpty)
        'type_id': typeId!.join(','),
      if (categoryId != null && categoryId!.isNotEmpty)
        'category_id': categoryId!.join(','),
      if (tagId != null && tagId!.isNotEmpty) 'tag_id': tagId!.join(','),
      if (salesChannelId != null && salesChannelId!.isNotEmpty)
        'sales_channel_id': salesChannelId!.join(','),
      if (priceListId != null && priceListId!.isNotEmpty)
        'price_list_id': priceListId!.join(','),
    };
  }
}

/// Query for `GET /admin/products/:id`.
class AdminRetrieveProductParams {
  const AdminRetrieveProductParams({this.fields});

  final List<String>? fields;

  Map<String, dynamic> toQuery() {
    return {
      if (fields != null && fields!.isNotEmpty) 'fields': fields!.join(','),
    };
  }

  Map<String, dynamic> toJson() => toQuery();
}
