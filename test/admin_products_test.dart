import 'package:dio/dio.dart';
import 'package:mercur_client/mercur_client.dart';
import 'package:test/test.dart';

/// Stub Dio answering with a fixed payload and capturing the request.
Dio stubAdminProductsDio(
  Map<String, dynamic> Function(RequestOptions options) respond,
  void Function(RequestOptions options) onRequest,
) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:9000'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        onRequest(options);
        handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: respond(options),
          ),
        );
      },
    ),
  );
  return dio;
}

/// Forme wire réelle de `GET /admin/products` (backend 2.21, vérifié en
/// live le 2026-11-07) : variantes réduites à 6 clés (ni `product_id`,
/// ni dates), poids en nombre, catégories `{id, name, handle}`,
/// extras Mercur ignorés (`scoped_attributes`, ...).
Map<String, dynamic> liveListPayload() {
  return {
    'products': [
      {
        'id': 'prod_01M49343EE6788VXTV6Y2J8159',
        'title': 'Meridian Wire Buckle Clog',
        'subtitle': null,
        'status': 'published',
        'description': 'Meridian Wire Buckle Clog in Vintage Wood Roast.',
        'handle': 'meridian-wire-buckle-clog',
        'is_giftcard': false,
        'discountable': true,
        'thumbnail': 'https://cdn.example.com/1.png',
        'weight': 1200,
        'length': null,
        'material': null,
        'created_at': '2026-10-06T17:10:32.673Z',
        'updated_at': '2026-10-06T17:10:32.673Z',
        'deleted_at': null,
        'metadata': null,
        'collection': null,
        'categories': [
          {
            'id': 'pcat_01M493402WBDCPWZWFA2RV2TYV',
            'name': 'Flip Flops',
            'handle': 'flip-flops',
          },
        ],
        'variants': [
          {
            'id': 'variant_01M49344X4X1Y1FR6IDXJNQCHYT',
            'title': 'EU 40',
            'sku': 'MERIDIANWIREBUCKLECLOG-EU40',
            'manage_inventory': false,
            'allow_backorder': false,
            'variant_rank': 0,
          },
        ],
        'scoped_attributes': [],
        'product_attribute_values': [
          {'id': 'pattrval_01', 'name': '40'},
        ],
      },
    ],
    'count': 1,
    'offset': 0,
    'limit': 15,
  };
}

void main() {
  group('Admin wire encoding', () {
    test('single-element lists stay arrays on the wire', () {
      final mercur = Mercur(
        const Configuration(
          baseUrl: 'http://localhost:9000',
          publishableKey: 'pk_test',
        ),
      );
      // Sans ça, `status: ['published']` part en `?status=published`
      // (scalaire) → 400 Medusa. Vérifié en live le 2026-11-07.
      expect(
        mercur.adminDio.options.listFormat,
        equals(ListFormat.multiCompatible),
      );
    });
  });

  group('AdminProductsResource', () {
    test('list hits GET /admin/products with filters', () async {
      RequestOptions? captured;
      final resource = AdminProductsResource(
        stubAdminProductsDio(
          (options) {
            expect(options.method, equals('GET'));
            expect(options.path, equals('/admin/products'));
            return liveListPayload();
          },
          (options) => captured = options,
        ),
      );

      final res = await resource.list(
        const AdminListProductsParams(
          limit: 20,
          status: ['published'],
          priceListId: ['pl_01'],
        ),
      );
      expect(captured?.method, equals('GET'));
      expect(captured?.queryParameters['limit'], equals(20));
      expect(
        captured?.queryParameters['status'],
        equals(['published']),
      );
      // Filtres id : forme CSV (`price_list_id=a,b`), acceptée
      // par le validateur (200 vérifié en live).
      expect(
        captured?.queryParameters['price_list_id'],
        equals('pl_01'),
      );
      expect(res.count, equals(1));
      final product = res.products.single;
      expect(product.id, equals('prod_01M49343EE6788VXTV6Y2J8159'));
      expect(product.title, equals('Meridian Wire Buckle Clog'));
      expect(product.weight, equals(1200));
      expect(product.categories.single.name, equals('Flip Flops'));
      final variant = product.variants.single;
      expect(variant.sku, equals('MERIDIANWIREBUCKLECLOG-EU40'));
      expect(variant.productId, isNull);
    });

    test('list decodes an empty envelope', () async {
      final resource = AdminProductsResource(
        stubAdminProductsDio(
          (_) => const {'products': [], 'count': 0, 'offset': 0, 'limit': 15},
          (_) {},
        ),
      );

      final res = await resource.list();
      expect(res.products, isEmpty);
      expect(res.count, equals(0));
    });

    test('retrieve hits GET /admin/products/:id', () async {
      RequestOptions? captured;
      final resource = AdminProductsResource(
        stubAdminProductsDio(
          (options) {
            expect(options.method, equals('GET'));
            expect(
              options.path,
              equals('/admin/products/prod_01'),
            );
            return {
              'product': {
                'id': 'prod_01',
                'title': 'Runner',
                'handle': 'runner',
                'status': 'published',
              },
            };
          },
          (options) => captured = options,
        ),
      );

      final res = await resource.retrieve('prod_01');
      expect(captured?.method, equals('GET'));
      expect(res.product.status, equals('published'));
    });
  });
}
