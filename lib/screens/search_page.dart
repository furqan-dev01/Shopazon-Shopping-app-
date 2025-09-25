import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _queryController = TextEditingController();
  RangeValues _priceRange = const RangeValues(0, 1000);
  String? _selectedCategoryId;
  String? _selectedBrand;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() {});
    });
  }

  Query _buildQuery() {
    // To avoid composite index issues, only filter by category on server; do other filters client-side.
    if (_selectedCategoryId != null) {
      return FirestoreService.products.where('categoryId', isEqualTo: _selectedCategoryId).limit(100);
    }
    return FirestoreService.products.limit(100);
  }

  bool _clientFilter(Map<String, dynamic> data) {
    final String name = (data['name'] as String? ?? '').toLowerCase();
    final String brand = (data['brand'] as String? ?? '').toLowerCase();
    final double price = (data['discountPrice'] ?? data['price'] ?? 0).toDouble();

    final q = _queryController.text.trim().toLowerCase();
    if (q.isNotEmpty && !name.contains(q)) {
      return false;
    }
    if (_selectedBrand != null && _selectedBrand!.isNotEmpty) {
      final sel = _selectedBrand!.toLowerCase();
      if (!brand.contains(sel)) return false;
    }
    if (price < _priceRange.start || price > _priceRange.end) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: TextField(
          controller: _queryController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search products...',
            border: InputBorder.none,
          ),
          onChanged: _onQueryChanged,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _queryController.clear();
              _onQueryChanged('');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _buildQuery().snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final rawDocs = snapshot.data?.docs ?? [];
                final docs = rawDocs.where((d) => _clientFilter(d.data() as Map<String, dynamic>)).toList();
                final ids = docs.map((d) => d.id).toList();
                if (docs.isEmpty) {
                  return const Center(child: Text('No products found'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final String? imageUrl = data['image'] as String?;
                    final String name = (data['name'] as String?) ?? 'Product';
                    final double price = (data['discountPrice'] ?? data['price'] ?? 0).toDouble();
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamed('/product', arguments: {
                          'ids': ids,
                          'index': index,
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                              child: SizedBox(
                                height: 120,
                                width: double.infinity,
                                child: (imageUrl == null || imageUrl.isEmpty)
                                    ? Container(color: Colors.grey[200], child: const Icon(Icons.image, color: Colors.grey))
                                    : Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.grey[200], child: const Icon(Icons.image, color: Colors.grey))),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  Text('\u00024${price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF6B35))),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              const Text('Price'),
              Expanded(
                child: RangeSlider(
                  values: _priceRange,
                  min: 0,
                  max: 5000,
                  divisions: 50,
                  labels: RangeLabels(_priceRange.start.toStringAsFixed(0), _priceRange.end.toStringAsFixed(0)),
                  onChanged: (values) => setState(() => _priceRange = values),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _CategoryDropdown(value: _selectedCategoryId, onChanged: (v) => setState(() => _selectedCategoryId = v))),
              const SizedBox(width: 12),
              Expanded(child: _BrandField(value: _selectedBrand, onChanged: (v) => setState(() => _selectedBrand = v))),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  const _CategoryDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirestoreService.getCategories(),
      builder: (context, snapshot) {
        final items = <DropdownMenuItem<String?>>[
          const DropdownMenuItem(value: null, child: Text('All Categories')),
        ];
        final docs = snapshot.data?.docs ?? [];
        for (final d in docs) {
          items.add(DropdownMenuItem(value: d.id, child: Text((d.data() as Map<String, dynamic>)['name'] as String? ?? 'Category')));
        }
        return DropdownButtonFormField<String?>(
          value: value,
          items: items,
          onChanged: onChanged,
          decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
        );
      },
    );
  }
}

class _BrandField extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  const _BrandField({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(text: value ?? '');
    return TextField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Brand', border: OutlineInputBorder()),
      onChanged: onChanged,
    );
  }
}
