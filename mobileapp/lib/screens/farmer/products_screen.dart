import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/models/product.dart';
import 'package:mobileapp/services/interfaces/product_service.dart';
import 'package:mobileapp/widgets/brand.dart';
import 'package:mobileapp/widgets/farmer_page.dart';
import 'package:mobileapp/widgets/form_widgets.dart';
import 'product_form_screen.dart';

class ProductsScreen extends StatefulWidget {
  final ProductService service;

  const ProductsScreen({super.key, required this.service});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> products = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      products = await widget.service.myProducts();
    } catch (e) {
      error = e is String
          ? e
          : 'Could not load products. Check your connection.';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> openForm([Product? item]) async {
    final saved = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductFormScreen(service: widget.service, product: item),
      ),
    );
    if (!mounted || saved == null) return;
    setState(() {
      if (item == null) {
        products = [saved, ...products];
      } else {
        products = [for (final p in products) p.id == saved.id ? saved : p];
      }
    });
  }

  Widget productCard(Product item) {
    final available = item.stock > 0;
    return panel([
      Row(
        children: [
          Expanded(child: Text(item.name, style: titleStyle(16))),
          TextButton.icon(
            onPressed: () => openForm(item),
            icon: graphic('edit'),
            label: Text('Edit', style: body(bold: true, color: green)),
          ),
        ],
      ),
      Text(item.category, style: body(size: 12, color: muted)),
      const Divider(height: 24),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Text(
            'NPR ${item.price.toStringAsFixed(2)} / ${item.unit}',
            style: body(bold: true),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: available
                  ? const Color(0xffe2f5e5)
                  : const Color(0xffffefcd),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              available
                  ? 'In stock · ${item.stock} ${item.unit}'
                  : 'Out of stock',
              style: body(
                size: 12,
                bold: true,
                color: available ? green : const Color(0xff724b00),
              ),
            ),
          ),
        ],
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => FarmerPage(
    title: 'My products',
    back: true,
    busy: loading,
    onRefresh: loadProducts,
    actions: [
      IconButton(
        onPressed: loadProducts,
        tooltip: 'Refresh products',
        icon: const Icon(Icons.refresh, color: green),
      ),
    ],
    children: [
      if (error != null)
        panel([
          Text(error!, style: body()),
          const SizedBox(height: 16),
          action('Retry', loadProducts),
        ])
      else if (!loading) ...[
        if (products.isEmpty)
          panel([
            const SizedBox(height: 16),
            const Icon(Icons.eco_outlined, size: 44, color: green),
            const SizedBox(height: 12),
            Text(
              'No products yet',
              textAlign: TextAlign.center,
              style: titleStyle(18),
            ),
            const SizedBox(height: 6),
            Text(
              'Add your first product with a price and available stock.',
              textAlign: TextAlign.center,
              style: body(color: muted),
            ),
            const SizedBox(height: 16),
          ]),
        action('Add product', () => openForm()),
        const SizedBox(height: 16),
        for (final product in products) productCard(product),
      ],
    ],
  );
}
