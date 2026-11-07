import 'package:dio/dio.dart';

import '../../models/models.dart';

/// Admin products (`GET /admin/products`, `GET /admin/products/:id`).
///
/// Tranche 1 : lecture seule (list + retrieve). Les écritures produit
/// côté admin (create/update/delete) viendront dans une tranche dédiée
/// après vérification de leurs validateurs.
class AdminProductsResource {
  AdminProductsResource(this._dio);

  final Dio _dio;

  /// `GET /admin/products`.
  Future<AdminProductListRes> list([
    AdminListProductsParams? query,
  ]) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/admin/products',
      queryParameters: query?.toQuery(),
    );
    return AdminProductListRes.fromJson(res.data ?? const {});
  }

  /// `GET /admin/products/:id`.
  Future<AdminProductRes> retrieve(
    String id, [
    AdminRetrieveProductParams? query,
  ]) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/admin/products/$id',
      queryParameters: query?.toQuery(),
    );
    return AdminProductRes.fromJson(res.data ?? const {});
  }
}
