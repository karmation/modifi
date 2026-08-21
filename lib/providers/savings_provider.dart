import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final savingsProvider = StateNotifierProvider<SavingsNotifier, int>((ref) {
  return SavingsNotifier();
});

class SavingsNotifier extends StateNotifier<int> {
  SavingsNotifier() : super(0) {
    _loadSavings();
  }

  static const String _key = 'modifi_savings_bytes';

  Future<void> _loadSavings() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt(_key) ?? 0;
  }

  Future<void> addSavings(int bytesSaved) async {
    if (bytesSaved <= 0) return;
    
    final newTotal = state + bytesSaved;
    state = newTotal;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, newTotal);
  }

  Future<void> clearSavings() async {
    state = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  String get formattedSavings {
    if (state < 1024) return '$state B';
    if (state < 1024 * 1024) return '${(state / 1024).toStringAsFixed(1)} KB';
    if (state < 1024 * 1024 * 1024) return '${(state / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(state / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}
