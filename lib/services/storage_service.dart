import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/flight_model.dart';
 // CRITICAL IMPORT

class StorageService {
  static const String _historyKey = 'search_history';

  Future<void> saveSearch(SearchCriteria criteria) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(_historyKey) ?? [];
    
    history.insert(0, json.encode(criteria.toJson()));
    if (history.length > 5) history = history.sublist(0, 5);
    
    await prefs.setStringList(_historyKey, history);
  }

  Future<List<SearchCriteria>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? history = prefs.getStringList(_historyKey);
    
    if (history == null) return [];
    
    // We map carefully to catch any individual corrupted items
    return history.map((e) {
      try {
        final Map<String, dynamic> data = json.decode(e);
        return SearchCriteria.fromJson(data);
      } catch (err) {
        return null; 
      }
    })
    .where((item) => item != null) 
    .cast<SearchCriteria>()       
    .toList();
  }
}