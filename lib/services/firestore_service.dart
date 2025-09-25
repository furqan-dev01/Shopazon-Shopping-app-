import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Banner Collection
  static CollectionReference get banners => _firestore.collection('banners');
  
  // Flash Sale Collection
  static CollectionReference get flashSale => _firestore.collection('flash_sale');
  
  // Products Collection
  static CollectionReference get products => _firestore.collection('products');
  
  // Categories Collection
  static CollectionReference get categories => _firestore.collection('categories');
  
  // Homepage config
  static DocumentReference get homeConfig => _firestore.collection('config').doc('homepage');
  // Flash config (holds endTime)
  static DocumentReference get flashConfig => _firestore.collection('config').doc('flash');

  // Get banners for carousel
  static Stream<QuerySnapshot> getBanners() {
    return banners
        .orderBy('order')
        .snapshots();
  }

  // Get flash sale products
  static Stream<QuerySnapshot> getFlashSaleProducts() {
    return flashSale
        .where('isActive', isEqualTo: true)
        .orderBy('discount', descending: true)
        .snapshots();
  }

  // Discounted products: price > discountPrice
  static Stream<QuerySnapshot> getDiscountedProducts({int limit = 10}) {
    return products
        .where('discountPrice', isGreaterThan: 0)
        .orderBy('discountPrice')
        .limit(limit)
        .snapshots();
  }

  // Products by tag (e.g., 'flash')
  static Stream<QuerySnapshot> getProductsByTag(String tag, {int limit = 10}) {
    return products
        .where('tags', arrayContains: tag)
        .limit(limit)
        .snapshots();
  }

  // Subcategories by category id
  static Stream<QuerySnapshot> getSubcategories(String categoryId) {
    return categories.doc(categoryId).collection('subcategories').orderBy('name').snapshots();
  }

  // Products under category/subcategory
  static Stream<QuerySnapshot> getProductsByCategory({required String categoryId, String? subcategoryId, int limit = 20}) {
    Query ref = products.where('categoryId', isEqualTo: categoryId);
    if (subcategoryId != null) {
      ref = ref.where('subcategoryId', isEqualTo: subcategoryId);
    }
    return ref.limit(limit).snapshots();
  }

  // Homepage config fetch
  static Stream<DocumentSnapshot> getHomeConfig() {
    return homeConfig.snapshots();
  }

  static Stream<DocumentSnapshot> getFlashConfig() {
    return flashConfig.snapshots();
  }

  // Single product
  static Stream<DocumentSnapshot> getProductById(String productId) {
    return products.doc(productId).snapshots();
  }

  // Get categories
  static Stream<QuerySnapshot> getCategories() {
    return categories
        .orderBy('name')
        .snapshots();
  }

  // Add a new banner (for admin use)
  static Future<void> addBanner({
    required String title,
    required String subtitle,
    required String imageUrl,
    required String actionUrl,
    required int order,
  }) async {
    await banners.add({
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'actionUrl': actionUrl,
      'order': order,
      'createdAt': FieldValue.serverTimestamp(),
      'isActive': true,
    });
  }

  // Add a flash sale product (for admin use)
  static Future<void> addFlashSaleProduct({
    required String name,
    required double price,
    required double originalPrice,
    required String imageUrl,
    required String category,
    required int stock,
  }) async {
    final discount = ((originalPrice - price) / originalPrice * 100).round();
    
    await flashSale.add({
      'name': name,
      'price': price,
      'originalPrice': originalPrice,
      'discount': discount,
      'imageUrl': imageUrl,
      'category': category,
      'stock': stock,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ----- Catalog seed helpers (admin use) -----
  static Future<void> addCategory({
    required String categoryId,
    required String name,
    String? icon,
  }) async {
    await categories.doc(categoryId).set({
      'name': name,
      if (icon != null) 'icon': icon,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> addSubcategory({
    required String categoryId,
    required String subcategoryId,
    required String name,
    String? image,
  }) async {
    await categories
        .doc(categoryId)
        .collection('subcategories')
        .doc(subcategoryId)
        .set({
      'name': name,
      if (image != null) 'image': image,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> addProduct({
    required String productId,
    required String name,
    required num price,
    num? discountPrice,
    required String categoryId,
    required String subcategoryId,
    String? image,
    List<String>? tags,
  }) async {
    await products.doc(productId).set({
      'name': name,
      'price': price,
      if (discountPrice != null) 'discountPrice': discountPrice,
      'categoryId': categoryId,
      'subcategoryId': subcategoryId,
      if (image != null) 'image': image,
      if (tags != null) 'tags': tags,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
