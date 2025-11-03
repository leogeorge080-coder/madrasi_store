// lib/products_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'cart.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';
import 'storage_image.dart'; // storageThumbUrl / storageLargeUrl

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _sb = Supabase.instance.client;

  bool _loading = true;

  // Full dataset (active) → filtered rows for display
  List<Map<String, dynamic>> _all = [];
  List<Map<String, dynamic>> _rows = [];

  // Categories
  List<Map<String, dynamic>> _categories = [];
  String? _selectedCategoryId;

  // Search
  final _searchCtrl = TextEditingController();
  String _q = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    setState(() => _loading = true);
    try {
      final cats = await _sb
          .from('categories')
          .select('id,name,slug')
          .order('name');
      _categories = (cats as List).cast<Map<String, dynamic>>();
      await _load();
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Init error: $e')));
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await _sb
          .from('products')
          .select(
            'id,name,images,is_active,category_id,product_variants(price_cents)',
          )
          .order('created_at', ascending: false);

      final list = (data as List).cast<Map<String, dynamic>>();
      _all = list.where((p) => (p['is_active'] ?? true) == true).toList();
      _applyClientFilters();
      setState(() => _loading = false);
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Load error: $e')));
    }
  }

  void _applyClientFilters() {
    Iterable<Map<String, dynamic>> rows = _all;

    if (_selectedCategoryId != null) {
      rows = rows.where(
        (p) => (p['category_id']?.toString() ?? '') == _selectedCategoryId,
      );
    }

    if (_q.trim().isNotEmpty) {
      final q = _q.trim().toLowerCase();
      rows = rows.where(
        (p) => (p['name'] ?? '').toString().toLowerCase().contains(q),
      );
    }

    _rows = rows.map((p) {
      final variants = (p['product_variants'] ?? []) as List;
      final priceCents = variants.isEmpty
          ? 0
          : (variants.first['price_cents'] as int);
      return {
        'id': p['id'],
        'name': p['name'],
        'images': p['images'],
        'price_cents': priceCents,
        'category_id': p['category_id'],
      };
    }).toList();
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      _q = v;
      if (_q.trim().isNotEmpty) _selectedCategoryId = null; // global search
      _applyClientFilters();
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Madrasi — Products'),
        actions: [
          AnimatedBuilder(
            animation: cart,
            builder: (_, __) {
              final count = cart.totalQty;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CartScreen()),
                      );
                    },
                  ),
                  if (count > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search (e.g. rice, chips)…',
                prefixIcon: const Icon(Icons.search, size: 18),
                suffixIcon: (_q.isNotEmpty || _searchCtrl.text.isNotEmpty)
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          _q = '';
                          _applyClientFilters();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
              ),
              onChanged: _onSearchChanged,
              onSubmitted: (v) {
                _q = v;
                if (_q.trim().isNotEmpty) _selectedCategoryId = null;
                _applyClientFilters();
                setState(() {});
              },
            ),
          ),

          // Category chips (with an "All" chip)
          if (_categories.isNotEmpty)
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                scrollDirection: Axis.horizontal,
                itemBuilder: (_, i) {
                  if (i == 0) {
                    final selected = _selectedCategoryId == null;
                    return ChoiceChip(
                      label: const Text('All'),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _selectedCategoryId = null;
                          _q = '';
                          _searchCtrl.clear();
                          _applyClientFilters();
                        });
                      },
                    );
                  }
                  final c = _categories[i - 1];
                  final selected = _selectedCategoryId == c['id'];
                  return ChoiceChip(
                    label: Text(c['name']),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _q = '';
                        _searchCtrl.clear();
                        _selectedCategoryId = selected
                            ? null
                            : (c['id'] as String);
                        _applyClientFilters();
                      });
                    },
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemCount: _categories.length + 1,
              ),
            ),

          // Grid (6 items per row)
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: GridView.builder(
                      padding: const EdgeInsets.all(6),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 6, // <<< six per row
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                            childAspectRatio: 0.85, // a bit taller for text
                          ),
                      itemCount: _rows.length,
                      itemBuilder: (_, i) {
                        final p = _rows[i];
                        final List imgs = (p['images'] ?? []) as List;
                        final imgPath = imgs.isNotEmpty ? imgs.first : null;

                        // 120x120 thumbnails for dense grid
                        final imgUrl = storageThumbUrl(
                          imgPath,
                          width: 120,
                          height: 120,
                        );

                        final priceCents = (p['price_cents'] ?? 0) as int;

                        return InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProductDetailScreen(product: p),
                              ),
                            );
                          },
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AspectRatio(
                                  aspectRatio: 1,
                                  child: imgUrl == null
                                      ? const ColoredBox(
                                          color: Color(0xFFEFEFEF),
                                        )
                                      : Image.network(
                                          imgUrl,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    4,
                                    4,
                                    4,
                                    1,
                                  ),
                                  child: Text(
                                    p['name'] ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: Text(
                                    '£ ${(priceCents / 100).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
