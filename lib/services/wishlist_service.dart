import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class WishlistService {
  static const String _wishlistKey = 'wishlist_products';
  
  // Add product to wishlist
  static Future<void> addToWishlist(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> wishlist = await getWishlistAsync();
    if (!wishlist.contains(productId)) {
      wishlist.add(productId);
      await prefs.setStringList(_wishlistKey, wishlist);
    }
  }
  
  // Remove product from wishlist
  static Future<void> removeFromWishlist(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> wishlist = await getWishlistAsync();
    wishlist.remove(productId);
    await prefs.setStringList(_wishlistKey, wishlist);
  }
  
  // Get wishlist asynchronously
  static Future<List<String>> getWishlistAsync() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_wishlistKey) ?? [];
  }
  
  // Check if product is in wishlist
  static Future<bool> isInWishlist(String productId) async {
    final wishlist = await getWishlistAsync();
    return wishlist.contains(productId);
  }
  
  // Toggle wishlist status
  static Future<bool> toggleWishlist(String productId) async {
    final isInList = await isInWishlist(productId);
    if (isInList) {
      await removeFromWishlist(productId);
      return false;
    } else {
      await addToWishlist(productId);
      return true;
    }
  }
}
