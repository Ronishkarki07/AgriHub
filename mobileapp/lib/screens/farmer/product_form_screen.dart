import 'package:material_ui/material_ui.dart';
import 'package:mobileapp/constants/colors.dart';
import 'package:mobileapp/models/product.dart';
import 'package:mobileapp/services/interfaces/product_service.dart';
import 'package:mobileapp/widgets/brand.dart';
import 'package:mobileapp/widgets/farmer_page.dart';
import 'package:mobileapp/widgets/form_widgets.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductService service;
  final Product? product;

  const ProductFormScreen({super.key, required this.service, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  late final price = TextEditingController(
    text: widget.product?.price.toStringAsFixed(2),
  );
  late final stock = TextEditingController(
    text: widget.product?.stock.toString(),
  );
  String category = 'Vegetables';
  late String unit = widget.product?.unit ?? 'kg';
  bool saving = false;

  @override
  void dispose() {
    name.dispose();
    price.dispose();
    stock.dispose();
    super.dispose();
  }

  String? validatePrice(String? input) {
    final value = input?.trim() ?? '';
    if (!RegExp(r'^[0-9]{1,8}(\.[0-9]{1,2})?$').hasMatch(value) ||
        double.parse(value) <= 0) {
      return 'Enter a positive price up to 99,999,999.99.';
    }
    return null;
  }

  String? validateStock(String? input) {
    final value = int.tryParse(input?.trim() ?? '', radix: 10);
    final minimum = widget.product == null ? 1 : 0;
    if (value == null || value < minimum || value > 999999) {
      return 'Enter a whole number from $minimum to 999,999.';
    }
    return null;
  }

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    final amount = double.parse(price.text.trim());
    final quantity = int.parse(stock.text.trim(), radix: 10);
    final item = widget.product;
    setState(() => saving = true);
    try {
      final saved = item == null
          ? await widget.service.publishProduct(
              name: name.text.trim(),
              category: category,
              unit: unit,
              price: amount,
              stock: quantity,
            )
          : await widget.service.updateProduct(
              item.id,
              price: amount,
              stock: quantity,
            );
      if (mounted) Navigator.pop(context, saved);
    } catch (error) {
      if (mounted) {
        setState(() => saving = false);
        showError(context, error);
      }
    }
  }

  Widget choice(
    String label,
    String value,
    List<String> options,
    ValueChanged<String> select,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: body(size: 12, bold: true)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          style: body(),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.outline),
            ),
          ),
          items: [
            for (final option in options)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: (next) {
            if (next != null) setState(() => select(next));
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.product;
    const gap = SizedBox(height: 16);
    return FarmerPage(
      title: item == null ? 'Add product' : 'Edit price and stock',
      busy: saving,
      back: true,
      children: [
        Form(
          key: form,
          child: Column(
            children: [
              if (item == null)
                panel([
                  heading('Product details'),
                  field(
                    'Product name',
                    name,
                    hint: 'e.g. Tomatoes',
                    validate: (input) {
                      final text = input?.trim() ?? '';
                      return text.isEmpty || text.length > 100
                          ? 'Enter a name of 1 to 100 characters.'
                          : null;
                    },
                  ),
                  gap,
                  choice('Category', category, const [
                    'Vegetables',
                    'Fruits',
                    'Grains',
                    'Pulses',
                    'Dairy',
                    'Spices',
                    'Other',
                  ], (value) => category = value),
                  gap,
                  choice('Selling unit', unit, const [
                    'kg',
                    'litre',
                    'piece',
                    'dozen',
                    'bunch',
                  ], (value) => unit = value),
                ])
              else
                panel([
                  heading(item.name),
                  Text(item.category, style: body(color: muted)),
                ]),
              panel([
                heading('Price and availability'),
                field(
                  'Price per $unit (NPR)',
                  price,
                  hint: 'e.g. 75.50',
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validate: validatePrice,
                ),
                gap,
                field(
                  'Stock ($unit)',
                  stock,
                  hint: 'e.g. 20',
                  keyboard: TextInputType.number,
                  validate: validateStock,
                  onSubmitted: (_) => save(),
                ),
                if (item != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Set stock to 0 to mark this product out of stock.',
                    style: body(size: 12, color: muted),
                  ),
                ],
              ]),
              action(
                item == null ? 'Publish product' : 'Save changes',
                saving ? null : save,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
