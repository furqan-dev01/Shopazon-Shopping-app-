import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../screens/subcategories_page.dart';

typedef CategorySelect = void Function(String categoryId, String? subcategoryId);

class CategoriesSection extends StatelessWidget {
  final CategorySelect onSelect;
  final VoidCallback? onViewAll;
  const CategoriesSection({super.key, required this.onSelect, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Categories',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Shop by category',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onViewAll,
                child: Row(
                  children: const [
                    Text('View All', style: TextStyle(color: Color(0xFF0A58CA), fontWeight: FontWeight.w600)),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right, color: Color(0xFF0A58CA), size: 20),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: FirestoreService.getCategories(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final all = snapshot.data?.docs ?? [];
              if (all.isEmpty) {
                return const Text('No categories');
              }
              final docs = all.take(3).toList();
              return Column(
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < 3; i++) ...[
                        if (i < docs.length)
                          Expanded(child: _CategoryCard(
                            name: (docs[i].data() as Map<String, dynamic>)['name'] as String? ?? 'Category',
                            iconUrl: (docs[i].data() as Map<String, dynamic>)['icon'] as String?,
                            onTap: () {
                              final categoryId = docs[i].id;
                              final name = (docs[i].data() as Map<String, dynamic>)['name'] as String?;
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => SubcategoriesPage(categoryId: categoryId, categoryName: name)),
                              );
                              onSelect(categoryId, null);
                            },
                          ))
                        else
                          const Expanded(child: SizedBox.shrink()),
                        if (i != 2) const SizedBox(width: 12),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _ViewMoreCard(onTap: onViewAll),
                      const Expanded(child: SizedBox()),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String name;
  final String? iconUrl;
  final VoidCallback onTap;
  const _CategoryCard({required this.name, this.iconUrl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 130,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              clipBehavior: Clip.hardEdge,
              child: (iconUrl == null || iconUrl!.isEmpty)
                  ? const Icon(Icons.category, color: Colors.grey)
                  : Image.network(iconUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.category, color: Colors.grey)),
            ),
            const SizedBox(height: 12),
            Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _ViewMoreCard extends StatelessWidget {
  final VoidCallback? onTap;
  const _ViewMoreCard({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 130,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[300]!, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircleAvatar(radius: 28, backgroundColor: Color(0xFFF3F6FB), child: Icon(Icons.chevron_right, color: Color(0xFF0A58CA), size: 28)),
              SizedBox(height: 12),
              Text('View More', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
            ],
          ),
        ),
      ),
    );
  }
}


