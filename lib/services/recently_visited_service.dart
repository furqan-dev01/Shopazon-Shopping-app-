import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

class RecentlyVisitedService {
  static const String _key = 'recentlyVisited';
  static const int _maxItems = 6;

  static final StreamController<List<String>> _controller = StreamController<List<String>>.broadcast();
  static Stream<List<String>> get changes => _controller.stream;

  static Future<void> add(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> current = prefs.getStringList(_key) ?? <String>[];
    current.remove(productId);
    current.insert(0, productId);
    if (current.length > _maxItems) {
      current.removeRange(_maxItems, current.length);
    }
    await prefs.setStringList(_key, current);
    _controller.add(current);
  }

  static Future<List<String>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? <String>[];
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    _controller.add(<String>[]);
  }

  static Future<void> pushCurrent() async {
    final list = await getAll();
    _controller.add(list);
  }
}
