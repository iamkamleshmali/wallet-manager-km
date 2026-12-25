import 'package:flutter/material.dart';

/// Maps persisted Material icon codePoints to compile-time `const IconData` instances.
///
/// Using constant `IconData` references ensures Flutter release builds work with
/// `--tree-shake-icons` and avoids `non_const_argument_for_const_parameter` warnings.
class IconResolver {
  static const IconData defaultCategoryIcon = Icons.category_rounded;
  static const IconData defaultAccountIcon = Icons.account_balance_wallet_rounded;

  static const List<IconData> accountIcons = [
    Icons.account_balance_wallet_rounded,
    Icons.account_balance_rounded,
    Icons.payments_rounded,
    Icons.money_rounded,
    Icons.credit_card_rounded,
    Icons.trending_up_rounded,
    Icons.savings_rounded,
    Icons.qr_code_2_rounded,
    Icons.smartphone_rounded,
    Icons.wallet_rounded,
    Icons.currency_rupee_rounded,
    Icons.business_center_rounded,
  ];

  static const List<IconData> categoryIcons = [
    Icons.restaurant_rounded,
    Icons.shopping_bag_rounded,
    Icons.directions_car_rounded,
    Icons.receipt_long_rounded,
    Icons.movie_filter_rounded,
    Icons.medical_services_rounded,
    Icons.school_rounded,
    Icons.home_rounded,
    Icons.more_horiz_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.attach_money_rounded,
    Icons.card_giftcard_rounded,
    Icons.trending_up_rounded,
    Icons.savings_rounded,
    Icons.local_cafe_rounded,
    Icons.flight_rounded,
    Icons.fitness_center_rounded,
    Icons.pets_rounded,
    Icons.subscriptions_rounded,
    Icons.bolt_rounded,
    Icons.wifi_rounded,
    Icons.category_rounded,
    Icons.account_balance_wallet,
  ];

  static final Map<int, IconData> _iconMap = {
    for (final icon in accountIcons) icon.codePoint: icon,
    for (final icon in categoryIcons) icon.codePoint: icon,
    0xe040: Icons.account_balance_rounded,
  };

  static IconData resolve(
    int? codePoint, {
    IconData fallback = defaultCategoryIcon,
  }) {
    if (codePoint == null) return fallback;
    return _iconMap[codePoint] ?? fallback;
  }
}
