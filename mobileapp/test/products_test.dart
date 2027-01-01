import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/models/farmer_profile.dart';
import 'package:mobileapp/models/product.dart';
import 'package:mobileapp/screens/farmer/farmer_profile_screen.dart';
import 'package:mobileapp/services/farmer_api.dart';
import 'package:mobileapp/services/interfaces/product_service.dart';

class TestProducts implements ProductService {
  final rows = <Product>[];

  @override
  Future<List<Product>> myProducts() async => List.of(rows);

  @override
  Future<Product> publishProduct({
    required String name,
    required String category,
    required String unit,
    required double price,
    required int stock,
  }) async {
    final product = Product.fromJson({
      'id': 1,
      'name': name,
      'category': category,
      'unit': unit,
      'price': price,
      'stock': stock,
    });
    rows.add(product);
    return product;
  }

  @override
  Future<Product> updateProduct(
    int id, {
    required double price,
    required int stock,
  }) async {
    final item = rows.singleWhere((item) => item.id == id);
    return rows[0] = Product.fromJson({
      'id': id,
      'name': item.name,
      'category': item.category,
      'unit': item.unit,
      'price': price,
      'stock': stock,
    });
  }
}

void main() {
  Future<void> openProducts(
    WidgetTester tester,
    String status,
    TestProducts products,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = FarmerApi('test@example.org', 'unused');
    final profile = FarmerProfile.fromJson({
      'code': 'F1',
      'displayName': 'Maya',
      'email': api.identifier,
      'role': 'FARMER',
      'status': status,
    });
    await tester.pumpWidget(
      MaterialApp(
        home: FarmerProfileScreen(
          profile: profile,
          profileService: api,
          verificationService: api,
          productService: products,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();
  }

  testWidgets('Unverified farmers see verification instead of a publish form', (
    tester,
  ) async {
    await openProducts(tester, 'Unsubmitted', TestProducts());
    expect(find.text('Farmer Verification'), findsOneWidget);
    expect(find.text('Add product'), findsNothing);
  });

  testWidgets(
    'Approved farmer can publish a valid product and change price and stock',
    (tester) async {
      final service = TestProducts();
      await openProducts(tester, 'Approved', service);
      Future<void> tap(String text) async {
        final button = find.text(text);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      Future<void> fill(String field, String input) async {
        await tester.enterText(find.byKey(ValueKey(field)), input);
        await tester.pumpAndSettle();
      }

      await tap('Add product');
      await fill('Product name', ' Tomatoes ');
      await fill('Price per kg (NPR)', '0');
      await fill('Stock (kg)', '-1');
      await tap('Publish product');
      expect(service.rows, isEmpty);
      expect(find.textContaining('positive price'), findsOneWidget);
      expect(find.textContaining('whole number'), findsOneWidget);

      await fill('Price per kg (NPR)', '75.50');
      await fill('Stock (kg)', '12');
      await tap('Publish product');
      expect(find.text('Tomatoes'), findsOneWidget);
      expect(find.text('NPR 75.50 / kg'), findsOneWidget);
      expect(find.text('In stock · 12 kg'), findsOneWidget);

      await tap('Edit');
      await fill('Price per kg (NPR)', '65.25');
      await fill('Stock (kg)', '0');
      await tap('Save changes');
      await tester.tap(find.byTooltip('Refresh products'));
      await tester.pumpAndSettle();
      expect(find.text('NPR 65.25 / kg'), findsOneWidget);
      expect(find.text('Out of stock'), findsOneWidget);
      expect(service.rows.single.stock, 0);
    },
  );
}
