import 'package:flutter/material.dart';
import 'cart.dart';
import 'storage_image.dart'; // <-- use large transform

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product; // expects: id,name,images,price_cents
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final List imgs = (p['images'] ?? []) as List;
    final imgPath = imgs.isNotEmpty ? imgs.first : null;
    final imgUrl = storageLargeUrl(imgPath); // 900x900
    final priceCents = (p['price_cents'] ?? 0) as int;

    return Scaffold(
      appBar: AppBar(title: Text(p['name'] ?? 'Product')),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 1.1,
            child: imgUrl == null
                ? const ColoredBox(color: Color(0xFFEFEFEF))
                : Image.network(imgUrl, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              p['name'] ?? '',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '£ ${(priceCents / 100).toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Quantity'),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: qty > 1 ? () => setState(() => qty--) : null,
                ),
                Text('$qty', style: const TextStyle(fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => setState(() => qty++),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to Cart'),
              onPressed: () {
                cart.add(
                  productId: p['id'],
                  name: p['name'] ?? '',
                  priceCents: priceCents,
                  imageUrl: imgPath?.toString(), // keep filename (not URL)
                  qty: qty,
                );
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Added to cart')));
                Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
    );
  }
}
