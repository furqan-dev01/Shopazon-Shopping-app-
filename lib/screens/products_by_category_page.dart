import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class ProductsByCategoryPage extends StatelessWidget {
  final String categoryId;
  final String? subcategoryId;
  final String? title;
  const ProductsByCategoryPage({super.key, required this.categoryId, this.subcategoryId, this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title ?? 'Products')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService.getProductsByCategory(categoryId: categoryId, subcategoryId: subcategoryId, limit: 50),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No products found'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.7,
            ),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final String name = (data['name'] as String?) ?? 'Product';
              final double price = (data['price'] ?? 0).toDouble();
              final double discountPrice = (data['discountPrice'] ?? price).toDouble();
              final String? imageUrl = data['image'] as String?;
              return GestureDetector(
                onTap: () {
                  final productIds = docs.map((d) => d.id).toList();
                  Navigator.of(context).pushNamed(
                    '/product',
                    arguments: {'ids': productIds, 'index': index},
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text('\$${discountPrice.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF6B35))),
                                const SizedBox(width: 4),
                                if (discountPrice < price)
                                  Text('\$${price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                              ],
                            ),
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
    );
  }
}


