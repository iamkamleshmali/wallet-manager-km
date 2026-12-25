import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../utils/currency_formatter.dart';

class CurrencyOption {
  final String code;
  final String symbol;
  final String name;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.name,
  });
}

const List<CurrencyOption> kSupportedCurrencies = [
  CurrencyOption(code: 'INR', symbol: '₹', name: 'Indian Rupee'),
  CurrencyOption(code: 'USD', symbol: r'$', name: 'US Dollar'),
  CurrencyOption(code: 'EUR', symbol: '€', name: 'Euro'),
  CurrencyOption(code: 'GBP', symbol: '£', name: 'British Pound'),
  CurrencyOption(code: 'JPY', symbol: '¥', name: 'Japanese Yen'),
  CurrencyOption(code: 'AED', symbol: 'AED ', name: 'UAE Dirham'),
  CurrencyOption(code: 'SGD', symbol: r'S$', name: 'Singapore Dollar'),
  CurrencyOption(code: 'AUD', symbol: r'A$', name: 'Australian Dollar'),
  CurrencyOption(code: 'CAD', symbol: r'C$', name: 'Canadian Dollar'),
];

class CurrencyNotifier extends StateNotifier<String> {
  CurrencyNotifier() : super(CurrencyFormatter.defaultSymbol) {
    load();
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(AppConstants.prefCurrencySymbol);
      if (saved != null && saved.isNotEmpty) {
        CurrencyFormatter.defaultSymbol = saved;
        state = saved;
      }
    } catch (_) {
      // Keep default symbol
    }
  }

  Future<void> setSymbol(String symbol) async {
    CurrencyFormatter.defaultSymbol = symbol;
    state = symbol;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.prefCurrencySymbol, symbol);
    } catch (_) {
      // Keep in-memory state
    }
  }
}

final currencySymbolProvider =
    StateNotifierProvider<CurrencyNotifier, String>((ref) {
  return CurrencyNotifier();
});
