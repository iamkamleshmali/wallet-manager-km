import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    await NotificationService.instance.setReminderEnabled(value);
    setState(() => _reminderEnabled = value);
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
      setState(() {
        _reminderHour = picked.hour;
        _reminderMinute = picked.minute;
      });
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
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(title: const Text('Configuration')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Currency',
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
                    color: AppColors.accentSky.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.accentSky.withOpacity(0.28)),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '₹',
                    style: TextStyle(
                      color: AppColors.accentSky,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Indian Rupee (INR)',
                        style: TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Wallet Manager operates strictly in Indian Rupees (₹)',
                        style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle_rounded, color: AppColors.accentSky, size: 22),
              ],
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
                      color: AppColors.accentPink.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accentPink.withOpacity(0.28)),
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: AppColors.accentPink, size: 20),
                  ),
                  title: const Text(
                    'Daily Transaction Reminder',
                    style: TextStyle(color: AppColors.textPrimaryDark, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Reminds you every evening: "आज का record किया क्या? 💰"',
                    style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11.5),
                  ),
                  value: _reminderEnabled,
                  activeColor: AppColors.accentSky,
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
                              color: AppColors.accentIndigo.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.accentIndigo.withOpacity(0.28)),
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
                              color: AppColors.accentSky.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.accentSky.withOpacity(0.32)),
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
        ],
      ),
    );
  }
}
