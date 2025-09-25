import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../services/wishlist_service.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  List<String> _wishlistIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    final wishlist = await WishlistService.getWishlistAsync();
    setState(() {
      _wishlistIds = wishlist;
      _isLoading = false;
    });
  }

  Future<void> _removeFromWishlist(String productId) async {
    await WishlistService.removeFromWishlist(productId);
    await _loadWishlist();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Removed from wishlist'), duration: Duration(seconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist'),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _wishlistIds.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Your wishlist is empty', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      SizedBox(height: 8),
                      Text('Add products you love to see them here', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : StreamBuilder<QuerySnapshot>(
                  stream: FirestoreService.products.where(FieldPath.documentId, whereIn: _wishlistIds).snapshots(),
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
                        return GestureDetector(
                          onTap: () {
                            final productIds = docs.map((d) => d.id).toList();
                            Navigator.of(context).pushNamed(
                              '/product',
                              arguments: {'ids': productIds, 'index': index},
                            );
                          },
                          child: _WishlistProductCard(
                            data: data,
                            onRemove: () => _removeFromWishlist(doc.id),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}

class _WishlistProductCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onRemove;
  const _WishlistProductCard({required this.data, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final String name = (data['name'] as String?) ?? 'Product';
    final String? imageUrl = data['image'] as String?;
    final double price = (data['price'] ?? 0).toDouble();
    final double discountPrice = (data['discountPrice'] ?? price).toDouble();
    final double discountPercent = price > 0 ? ((price - discountPrice) / price * 100) : 0;
    final List<dynamic>? tags = data['tags'] as List<dynamic>?;
    final bool isFlash = (tags?.map((e) => e.toString()).toList() ?? const <String>[]).contains('flash');
    final bool hasDiscount = discountPrice < price;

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
              // Remove from wishlist button
              Positioned(
                right: 8,
                top: 8,
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))],
                    ),
                    child: const Icon(Icons.favorite, color: Colors.red, size: 20),
                  ),
                ),
              ),
              // Badges
              if (hasDiscount)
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
                    if (hasDiscount)
                      Text('\$${price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                  ],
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
