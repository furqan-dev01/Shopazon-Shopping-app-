import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import 'products_by_category_page.dart';

class SubcategoriesPage extends StatelessWidget {
  final String categoryId;
  final String? categoryName;
  const SubcategoriesPage({super.key, required this.categoryId, this.categoryName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName ?? 'Subcategories'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService.getSubcategories(categoryId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No subcategories found'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.1,
            ),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String name = (data['name'] as String?) ?? 'Subcategory';
              final String? imageUrl = data['image'] as String?;
              return GestureDetector(
                onTap: () {
                  final subId = docs[index].id;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductsByCategoryPage(
                        categoryId: categoryId,
                        subcategoryId: subId,
                        title: name,
                      ),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 90,
                          width: 120,
                          child: (imageUrl == null || imageUrl.isEmpty)
                              ? Container(color: Colors.grey[200], child: const Icon(Icons.image, color: Colors.grey))
                              : Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.grey[200], child: const Icon(Icons.image, color: Colors.grey))),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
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


