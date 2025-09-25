import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CartService {
  static const String _key = 'cart_items_v1';
  static final StreamController<Map<String, int>> _controller = StreamController<Map<String, int>>.broadcast();
  static Stream<Map<String, int>> get changes => _controller.stream;

  static Future<Map<String, int>> _read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return <String, int>{};
    final Map<String, dynamic> decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  static Future<void> _write(Map<String, int> map) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(map));
    _controller.add(map);
  }

  static Future<void> addOne(String productId) async {
    final map = await _read();
    final current = map[productId] ?? 0;
    map[productId] = current + 1;
    await _write(map);
  }

  static Future<void> removeOne(String productId) async {
    final map = await _read();
    final current = map[productId] ?? 0;
    if (current <= 1) {
      map.remove(productId);
    } else {
      map[productId] = current - 1;
    }
    await _write(map);
  }

  static Future<void> remove(String productId) async {
    final map = await _read();
    map.remove(productId);
    await _write(map);
  }

  static Future<void> clear() async {
    await _write(<String, int>{});
  }

  static Future<Map<String, int>> getAll() => _read();

  static Future<void> pushCurrent() async {
    final map = await _read();
    _controller.add(map);
  }
}
