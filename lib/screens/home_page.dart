import 'package:flutter/material.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/flash_sale_section.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/categories_section.dart';
import 'categories_page.dart';
import '../widgets/recently_visited_section.dart';
import '../widgets/discounted_products_section.dart';
import '../models/home_config.dart';
import '../services/firestore_service.dart';
import '../services/cart_service.dart';
import 'wishlist_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    CartService.pushCurrent();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            Column(
              children: [
                _buildHeader(),
                _buildSearchBar(),
                Expanded(child: _buildConfigDrivenBody()),
              ],
            ),
            const WishlistPage(),
            const ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        selectedIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Hamburger Menu
          IconButton(
            onPressed: () {
              // TODO: Implement drawer
            },
            icon: const Icon(Icons.menu, color: Colors.black87),
          ),
          
          // Logo and App Name
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0A58CA),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'S',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'ShopHub',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          
          // Notification and Cart Icons
          Row(
            children: [
              Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      // TODO: Navigate to notifications
                    },
                    icon: const Icon(Icons.notifications_outlined, color: Colors.black87),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          '3',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              StreamBuilder<Map<String, int>>(
                stream: CartService.changes,
                builder: (context, snapshot) {
                  final map = snapshot.data ?? const <String, int>{};
                  final int count = map.values.fold(0, (sum, qty) => sum + (qty));
                  return Stack(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed('/cart');
                        },
                        icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black87),
                      ),
                      if (count > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.all(Radius.circular(9)),
                            ),
                            child: Center(
                              child: Text(
                                count.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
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
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushNamed('/search'),
        child: AbsorbPointer(
          absorbing: true,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(24),
            ),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search products...',
                hintStyle: TextStyle(color: Colors.grey),
                prefixIcon: Icon(Icons.search, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConfigDrivenBody() {
    return StreamBuilder(
      stream: FirestoreService.getHomeConfig(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final config = HomeConfig.fromDoc(data);
        final sections = config.sections.isEmpty
            ? [
                HomeSectionConfig(type: 'banner', params: const {}),
                HomeSectionConfig(type: 'flash_sale', params: const {}),
                HomeSectionConfig(type: 'categories', params: const {}),
                HomeSectionConfig(type: 'recently_visited', params: const {}),
              ]
            : config.sections;

        return SingleChildScrollView(
          child: Column(
            children: [
              for (final section in sections) ...[
                _buildSection(section),
                SizedBox(height: section.type == 'recently_visited' ? 8 : 24),
              ],
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection(HomeSectionConfig section) {
    switch (section.type) {
      case 'banner':
        return const BannerCarousel();
      case 'flash_sale':
        return const FlashSaleSection();
      case 'categories':
        return CategoriesSection(
          onSelect: (c, s) {},
          onViewAll: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CategoriesPage()),
            );
          },
        );
      case 'recently_visited':
        return const RecentlyVisitedSection();
      case 'discounted':
        // Deprecated as a standalone section. Discounted products now show inside FlashSaleSection.
        return const SizedBox.shrink();
      default:
        return const SizedBox.shrink();
    }
  }
}
