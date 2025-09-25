import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:carousel_slider/carousel_controller.dart' as cs;
import '../services/firestore_service.dart';
import '../services/wishlist_service.dart';
import '../services/recently_visited_service.dart';
import '../services/cart_service.dart';

class ProductDetailPage extends StatefulWidget {
  final List<String> productIds; // ordered list for pagination
  final int initialIndex;
  const ProductDetailPage({super.key, required this.productIds, required this.initialIndex});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late int _currentIndex;
  final cs.CarouselSliderController _carousel = cs.CarouselSliderController();
  bool _isInWishlist = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.productIds.length - 1);
    _checkWishlistStatus();
    _trackVisit();
  }

  void _trackVisit() {
    final productId = widget.productIds[_currentIndex];
    RecentlyVisitedService.add(productId);
  }

  Future<void> _checkWishlistStatus() async {
    final productId = widget.productIds[_currentIndex];
    final isInWishlist = await WishlistService.isInWishlist(productId);
    if (mounted) {
      setState(() {
        _isInWishlist = isInWishlist;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final String productId = widget.productIds[_currentIndex];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            icon: Icon(_isInWishlist ? Icons.favorite : Icons.favorite_border),
            color: _isInWishlist ? Colors.yellow[700] : null,
            onPressed: () => _onWishlist(productId),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirestoreService.getProductById(productId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data?.data() as Map<String, dynamic>?;
          if (data == null) {
            return const Center(child: Text('Product not found'));
          }
          final String title = (data['name'] as String?) ?? 'Product';
          final double price = (data['price'] ?? 0).toDouble();
          final double discountPrice = (data['discountPrice'] ?? price).toDouble();
          final String? image = data['image'] as String?;
          final List<dynamic>? imagesRaw = data['images'] as List<dynamic>?; // optional multi-image field
          final List<String> images = _extractImages(primary: image, imagesRaw: imagesRaw);
          final List<dynamic>? tags = data['tags'] as List<dynamic>?;
          final String? description = data['description'] as String?;
          final double discountPercent = price > 0 ? ((price - discountPrice) / price * 100).clamp(0, 100) : 0;
          final bool hasDiscount = discountPrice > 0 && discountPrice < price;
          final bool isFlash = (tags?.map((e) => e.toString()).toList() ?? const <String>[]).contains('flash');

          return Column(
            children: [
              // Image slider with overlay pagination controls and swipe between products
              AspectRatio(
                aspectRatio: 1,
                child: GestureDetector(
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (velocity < 0) {
                      goNext();
                    } else if (velocity > 0) {
                      goPrev();
                    }
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CarouselSlider(
                  carouselController: _carousel,
                  options: CarouselOptions(
                    viewportFraction: 1.0,
                    height: double.infinity,
                    enableInfiniteScroll: false,
                  ),
                        items: _buildImagesFromList(images),
                      ),
                      // Badges (discount and flash) - only show if there's an actual discount
                      if (hasDiscount)
                        Positioned(
                          left: 12,
                          top: 12,
                          child: Row(
                            children: [
                              _Badge(
                                label: '-${discountPercent.toStringAsFixed(0)}%',
                                background: const Color(0xFFFF6B35),
                              ),
                              if (isFlash) const SizedBox(width: 8),
                              if (isFlash)
                                _Badge(
                                  label: 'FLASH',
                                  background: const Color(0xFF0A58CA),
                                ),
                            ],
                          ),
                        ),
                      // Prev/Next product buttons
                      Positioned(
                        left: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _NavCircleButton(
                            icon: Icons.chevron_left,
                            onTap: _currentIndex > 0 ? goPrev : null,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _NavCircleButton(
                            icon: Icons.chevron_right,
                            onTap: _currentIndex < widget.productIds.length - 1 ? goNext : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(' ${discountPrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFFF6B35))),
                          const SizedBox(width: 8),
                          if (discountPrice < price)
                            Text(' ${price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Description', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(description ?? 'No description available', style: const TextStyle(color: Colors.black87)),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _buildActions(context),
    );
  }

  List<String> _extractImages({String? primary, List<dynamic>? imagesRaw}) {
    final List<String> urls = [];
    if (imagesRaw != null) {
      for (final item in imagesRaw) {
        if (item is String && item.isNotEmpty) urls.add(item);
      }
    }
    if (urls.isEmpty && primary != null && primary.isNotEmpty) {
      urls.add(primary);
    }
    if (urls.isEmpty) urls.add('');
    return urls;
  }

  List<Widget> _buildImagesFromList(List<String> images) {
    return images
        .map((url) => Container(
              color: Colors.grey[200],
              child: (url.isEmpty)
                  ? const Icon(Icons.image, color: Colors.grey, size: 80)
                  : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image, color: Colors.grey, size: 80)),
            ))
        .toList();
  }

  Widget _buildActions(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, -2))]),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _onWishlist(widget.productIds[_currentIndex]),
                icon: Icon(_isInWishlist ? Icons.favorite : Icons.favorite_border),
                label: Text(_isInWishlist ? 'In Wishlist' : 'Wishlist'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _isInWishlist ? Colors.yellow[700] : null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () async {
                  final id = widget.productIds[_currentIndex];
                  await CartService.addOne(id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to cart'), duration: Duration(seconds: 1)),
                    );
                  }
                },
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add to Cart'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A58CA), foregroundColor: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Pagination controls and swipe
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void didUpdateWidget(covariant ProductDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  // GestureDetector wrapper for swipe can be added if needed; PageView across products is another option.
  // For explicit buttons:
  void goPrev() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
      _checkWishlistStatus();
      _trackVisit();
    }
  }

  void goNext() {
    if (_currentIndex < widget.productIds.length - 1) {
      setState(() => _currentIndex++);
      _checkWishlistStatus();
      _trackVisit();
    }
  }

  Future<void> _onWishlist(String productId) async {
    final wasAdded = await WishlistService.toggleWishlist(productId);
    setState(() {
      _isInWishlist = wasAdded;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(wasAdded ? 'Added to wishlist' : 'Removed from wishlist'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _onAddToCart(String productId) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to cart'), duration: Duration(seconds: 1)),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}

class _NavCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _NavCircleButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}