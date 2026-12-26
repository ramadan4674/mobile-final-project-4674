import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:midterm_mobile_app/providers/product_provider.dart';
import 'package:midterm_mobile_app/providers/auth_provider.dart';

void main() {
  test('List and details use separate requests and expose loading', () async {
    final paths = <String>[];
    final state = ProductProvider();
    final flags = <bool>[];
    state.addListener(() => flags.add(state.loading));
    await http.runWithClient(
      () async {
        await state.load();
        expect(state.products.single.id, 7);
        await state.load(id: 7);
        expect(state.selected!.description, 'Full description');
        expect(paths, ['/products', '/products/7']);
        expect(flags, [true, false, true, false]);
      },
      () => MockClient((request) async {
        paths.add(request.url.path);
        const item =
            '{"id":7,"category":"smartphones","title":"Phone","thumbnail":"image","description":"Full description","price":10}';
        return http.Response(
          paths.length == 1 ? '{"products":[$item]}' : item,
          200,
        );
      }),
    );
  });
  test('Failed download ends loading', () async {
    final state = ProductProvider();
    await http.runWithClient(
      () => state.load(),
      () => MockClient((_) async => http.Response('', 503)),
    );
    expect(state.failed, isTrue);
    expect(state.loading, isFalse);
  });
  test('Missing Firebase configuration cannot grant access', () async {
    final auth = AuthProvider(null);
    expect(await auth.login('person@example.com', 'password'), isFalse);
    expect(auth.user, isNull);
    expect(auth.error, 'setup');
  });
}
