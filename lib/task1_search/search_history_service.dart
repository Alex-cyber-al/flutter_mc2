import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const String _storageKey = 'search_history';
  static const int _maxItems = 10;

  final SharedPreferences _prefs;

  SearchHistoryService(this._prefs);

  List<String> getAll() {
    return List<String>.from(_prefs.getStringList(_storageKey) ?? []);
  }

  Future<void> add(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final history = getAll();
    history.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
    history.insert(0, trimmed);

    if (history.length > _maxItems) {
      history.removeRange(_maxItems, history.length);
    }

    await _prefs.setStringList(_storageKey, history);
  }

  Future<void> remove(String query) async {
    final history = getAll();
    history.remove(query);
    await _prefs.setStringList(_storageKey, history);
  }

  Future<void> clear() async {
    await _prefs.remove(_storageKey);
  }
}
