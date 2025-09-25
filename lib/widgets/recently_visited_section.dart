import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../services/recently_visited_service.dart';

class RecentlyVisitedSection extends StatefulWidget {
  const RecentlyVisitedSection({super.key});

  @override
  State<RecentlyVisitedSection> createState() => _RecentlyVisitedSectionState();
}

class _RecentlyVisitedSectionState extends State<RecentlyVisitedSection> {
  @override
  void initState() {
    super.initState();
    RecentlyVisitedService.pushCurrent();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recently Visited', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          StreamBuilder<List<String>>(
            stream: RecentlyVisitedService.changes,
            builder: (context, snapshot) {
              final ids = snapshot.data ?? <String>[];
              if (ids.isEmpty) {
                return const Text('No recently visited products');
              }
              final last6 = ids.take(6).toList();
              return StreamBuilder<QuerySnapshot>(
                stream: FirestoreService.products.where(FieldPath.documentId, whereIn: last6).snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snap.data?.docs ?? [];
                  // Preserve order of last6
                  final ordered = <QueryDocumentSnapshot>[];
                  for (final id in last6) {
                    final found = docs.where((d) => d.id == id).toList();
                    if (found.isNotEmpty) ordered.add(found.first);
                  }
                  final int itemCount = ordered.length;
                  if (itemCount == 0) {
                    return const Text('No recently visited products');
                  }
                  return GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: itemCount,
                    itemBuilder: (context, index) {
                      final doc = ordered[index];
                      final data = doc.data() as Map<String, dynamic>;
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushNamed('/product', arguments: {
                            'ids': last6,
                            'index': index,
                          });
                        },
                        child: _productCard(data),
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _productCard(Map<String, dynamic> data) {
    final String? imageUrl = data['image'] as String?;
    final double price = (data['price'] ?? 0).toDouble();
    return Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            child: SizedBox(
              height: 100,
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
                Text((data['name'] ?? 'Product') as String, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('\u0024${price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF6B35))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


