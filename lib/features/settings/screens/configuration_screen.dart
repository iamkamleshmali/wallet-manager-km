import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/currency_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';

class ConfigurationScreen extends ConsumerStatefulWidget {
  const ConfigurationScreen({super.key});

  @override
  ConsumerState<ConfigurationScreen> createState() => _ConfigurationScreenState();
}

class _ConfigurationScreenState extends ConsumerState<ConfigurationScreen> {
  bool _reminderEnabled = true;
  int _reminderHour = 20;
  int _reminderMinute = 0;

  @override
  void initState() {
    super.initState();
    _loadReminderPreferences();
  }

  Future<void> _loadReminderPreferences() async {
    final enabled = await NotificationService.instance.isReminderEnabled();
    final hour = await NotificationService.instance.getReminderHour();
    final minute = await NotificationService.instance.getReminderMinute();

    if (mounted) {
      setState(() {
        _reminderEnabled = enabled;
        _reminderHour = hour;
        _reminderMinute = minute;
      });
    }
  }

  Future<void> _toggleReminder(bool value) async {
    HapticFeedback.selectionClick();
    await NotificationService.instance.setReminderEnabled(value);
    if (mounted) {
      setState(() => _reminderEnabled = value);
    }
  }

  Future<void> _pickCurrency() async {
    final current = ref.read(currencySymbolProvider);
    final selected = await showModalBottomSheet<CurrencyOption>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  'Select Currency Symbol',
                  style: TextStyle(
                    color: AppColors.textPrimaryDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: kSupportedCurrencies.length,
                  separatorBuilder: (_, __) => const Divider(color: AppColors.darkDivider, height: 1),
                  itemBuilder: (_, index) {
                    final option = kSupportedCurrencies[index];
                    final isActive = option.symbol == current;
                    return ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      leading: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.accentSky.withValues(alpha: 0.18)
                              : Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          option.symbol.trim(),
                          style: TextStyle(
                            color: isActive ? AppColors.accentSky : AppColors.textPrimaryDark,
                            fontSize: option.symbol.trim().length > 2 ? 12 : 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      title: Text(
                        '${option.name} (${option.code})',
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: isActive
                          ? const Icon(Icons.check_circle_rounded, color: AppColors.accentSky)
                          : null,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.pop(ctx, option);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected != null) {
      await ref.read(currencySymbolProvider.notifier).setSymbol(selected.symbol);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Currency updated to ${selected.name} (${selected.symbol.trim()})')),
        );
      }
    }
  }

  Future<void> _pickReminderTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.accentSky,
              surface: AppColors.darkCard,
              onSurface: AppColors.textPrimaryDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      await NotificationService.instance.setReminderTime(picked.hour, picked.minute);
      if (mounted) {
        setState(() {
          _reminderHour = picked.hour;
          _reminderMinute = picked.minute;
        });
      }
    }
  }

  String _formatTime(int hour, int minute) {
    final tod = TimeOfDay(hour: hour, minute: minute);
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    final h = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final m = tod.minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    final activeSymbol = ref.watch(currencySymbolProvider);
    final activeCurrency = kSupportedCurrencies.firstWhere(
      (c) => c.symbol == activeSymbol,
      orElse: () => CurrencyOption(code: activeSymbol, symbol: activeSymbol, name: 'Custom Currency'),
    );

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(title: const Text('Configuration')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Display Currency',
            style: TextStyle(
              color: AppColors.textSecondaryDark,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          GlassCard(
            padding: EdgeInsets.zero,
            borderRadius: 20,
            child: InkWell(
              onTap: _pickCurrency,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.accentSky.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.accentSky.withValues(alpha: 0.28)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        activeSymbol.trim(),
                        style: TextStyle(
                          color: AppColors.accentSky,
                          fontSize: activeSymbol.trim().length > 2 ? 12 : 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${activeCurrency.name} (${activeCurrency.code})',
                            style: const TextStyle(
                              color: AppColors.textPrimaryDark,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Tap to change currency display symbol across the app',
                            style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textMutedDark, size: 22),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Daily Evening Reminder',
            style: TextStyle(
              color: AppColors.textSecondaryDark,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          GlassCard(
            padding: EdgeInsets.zero,
            borderRadius: 20,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  secondary: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.accentPink.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accentPink.withValues(alpha: 0.28)),
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: AppColors.accentPink, size: 20),
                  ),
                  title: const Text(
                    'Daily Transaction Reminder',
                    style: TextStyle(color: AppColors.textPrimaryDark, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Reminds you every evening to log today\'s expenses',
                    style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11.5),
                  ),
                  value: _reminderEnabled,
                  activeThumbColor: AppColors.accentSky,
                  activeTrackColor: AppColors.accentSky.withValues(alpha: 0.35),
                  onChanged: _toggleReminder,
                ),
                if (_reminderEnabled) ...[
                  const Divider(color: AppColors.darkDivider, height: 1),
                  InkWell(
                    onTap: _pickReminderTime,
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.accentIndigo.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.accentIndigo.withValues(alpha: 0.28)),
                            ),
                            child: const Icon(Icons.access_time_rounded, color: AppColors.accentIndigo, size: 20),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Text(
                              'Reminder Time',
                              style: TextStyle(
                                color: AppColors.textPrimaryDark,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.accentSky.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.accentSky.withValues(alpha: 0.32)),
                            ),
                            child: Text(
                              _formatTime(_reminderHour, _reminderMinute),
                              style: const TextStyle(
                                color: AppColors.accentSky,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Appearance',
            style: TextStyle(
              color: AppColors.textSecondaryDark,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            borderRadius: 20,
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.accentIndigo.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.accentIndigo.withValues(alpha: 0.28)),
                  ),
                  child: const Icon(Icons.dark_mode_rounded, color: AppColors.accentIndigo, size: 20),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fluid Glass Dark',
                        style: TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Obsidian dark mode optimized for OLED displays',
                        style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle_rounded, color: AppColors.accentSky, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
