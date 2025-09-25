import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class DiscountedProductsPage extends StatelessWidget {
  const DiscountedProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flash Sale'),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService.getDiscountedProducts(limit: 200),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final allDocs = snapshot.data?.docs ?? [];
          // Filter out products where discountPrice equals price (no actual discount)
          final docs = allDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final double price = (data['price'] ?? 0).toDouble();
            final double discountPrice = (data['discountPrice'] ?? price).toDouble();
            return discountPrice < price; // Only show products with actual discount
          }).toList();
          if (docs.isEmpty) {
            return const Center(child: Text('No discounted products available'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.72,
            ),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              return GestureDetector(
                onTap: () {
                  final productIds = docs.map((d) => d.id).toList();
                  Navigator.of(context).pushNamed(
                    '/product',
                    arguments: {'ids': productIds, 'index': index},
                  );
                },
                child: _ProductTile(data: data),
              );
            },
          );
        },
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final Map<String, dynamic> data;
  const _ProductTile({required this.data});

  @override
  Widget build(BuildContext context) {
    final String name = (data['name'] as String?) ?? 'Product';
    final String? imageUrl = data['image'] as String?;
    final double price = (data['price'] ?? 0).toDouble();
    final double discountPrice = (data['discountPrice'] ?? price).toDouble();
    final double discountPercent = price > 0 ? ((price - discountPrice) / price * 100) : 0;
    final List<dynamic>? tags = data['tags'] as List<dynamic>?;
    final bool isFlash = (tags?.map((e) => e.toString()).toList() ?? const <String>[]).contains('flash');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                child: SizedBox(
                  height: 140,
                  width: double.infinity,
                  child: (imageUrl == null || imageUrl.isEmpty)
                      ? Container(color: Colors.grey[200], child: const Icon(Icons.image, color: Colors.grey))
                      : Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.grey[200], child: const Icon(Icons.image, color: Colors.grey))),
                ),
              ),
              // Badges
              Positioned(
                left: 8,
                top: 8,
                child: Row(
                  children: [
                    _Badge(
                      label: '-${discountPercent.toStringAsFixed(0)}%',
                      background: const Color(0xFFFF6B35),
                    ),
                    if (isFlash) const SizedBox(width: 6),
                    if (isFlash)
                      _Badge(
                        label: 'FLASH',
                        background: const Color(0xFF0A58CA),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('\$${discountPrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFFF6B35))),
                    const SizedBox(width: 6),
                    Text('\$${price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFFFF6B35).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                  child: Text('-${discountPercent.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 10, color: Color(0xFFFF6B35), fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color background;
  const _Badge({required this.label, required this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 4, offset: const Offset(0, 1)),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }
}


