import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../models/github_release_model.dart';
import '../providers/update_provider.dart';

class ForceUpdateDialog extends ConsumerStatefulWidget {
  final GithubReleaseModel release;

  const ForceUpdateDialog({
    super.key,
    required this.release,
  });

  static Future<void> show(BuildContext context, GithubReleaseModel release) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      useRootNavigator: true,
      builder: (_) => ForceUpdateDialog(release: release),
    );
  }

  @override
  ConsumerState<ForceUpdateDialog> createState() => _ForceUpdateDialogState();
}

class _ForceUpdateDialogState extends ConsumerState<ForceUpdateDialog> {
  String? _installedVersion;

  @override
  void initState() {
    super.initState();
    _loadInstalledVersion();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(updateProvider.notifier).setRelease(widget.release);
    });
  }

  Future<void> _loadInstalledVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() => _installedVersion = info.version);
      }
    } catch (_) {
      // Fallback to AppConstants
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  Future<void> _launchGitHubReleases(BuildContext context) async {
    const releasesUrl =
        'https://github.com/${AppConstants.githubOwner}/${AppConstants.githubRepo}/releases/latest';
    final uri = Uri.tryParse(releasesUrl);
    if (uri != null) {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open GitHub Releases page.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final updateState = ref.watch(updateProvider);
    final isDownloading = updateState.status == UpdateStatus.downloading;
    final isDownloaded = updateState.status == UpdateStatus.downloaded;
    final hasError = updateState.status == UpdateStatus.error && updateState.errorMessage != null;
    final percent = (updateState.downloadProgress * 100).clamp(0, 100).toStringAsFixed(0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xEB0F172A),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.accentSky.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.accentSky.withValues(alpha: 0.35), width: 1.5),
                    ),
                    child: const Icon(
                      Icons.system_update_rounded,
                      color: AppColors.accentSky,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Update Available',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimaryDark,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),

                // Version Chips
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                      ),
                      child: Text(
                        'v${_installedVersion ?? AppConstants.currentVersion}',
                        style: const TextStyle(
                          color: AppColors.textSecondaryDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.textMutedDark),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentSky.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.accentSky.withValues(alpha: 0.40)),
                      ),
                      child: Text(
                        widget.release.tagName,
                        style: const TextStyle(
                          color: AppColors.accentSky,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Release Notes
                Container(
                  constraints: const BoxConstraints(maxHeight: 130),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      widget.release.body.isNotEmpty
                          ? widget.release.body
                          : 'Performance improvements and bug fixes.',
                      style: const TextStyle(
                        color: AppColors.textSecondaryDark,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Live Download Progress Bar
                if (isDownloading) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Downloading... $percent%',
                        style: const TextStyle(
                          color: AppColors.accentSky,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (updateState.totalBytes > 0)
                        Text(
                          '${_formatBytes(updateState.bytesReceived)} / ${_formatBytes(updateState.totalBytes)}',
                          style: const TextStyle(
                            color: AppColors.textSecondaryDark,
                            fontSize: 11,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: updateState.downloadProgress > 0 ? updateState.downloadProgress : null,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentSky),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Error Box + Browser Fallback
                if (hasError) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.expense.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.expense.withValues(alpha: 0.30)),
                    ),
                    child: Text(
                      updateState.errorMessage!,
                      style: const TextStyle(color: AppColors.expense, fontSize: 11.5),
                    ),
                  ),
                ],

                // Primary CTA
                if (isDownloading)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: () => ref.read(updateProvider.notifier).cancelDownload(),
                    child: const Text(
                      'Cancel Download',
                      style: TextStyle(color: AppColors.textSecondaryDark, fontWeight: FontWeight.w700),
                    ),
                  )
                else
                  GestureDetector(
                    onTap: () {
                      if (isDownloaded) {
                        ref.read(updateProvider.notifier).installExistingDownload();
                      } else {
                        ref.read(updateProvider.notifier).startDownloadAndInstall();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.accentSky, AppColors.accentIndigo],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentSky.withValues(alpha: 0.30),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Text(
                        isDownloaded ? 'Install Now' : 'Download & Install',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF060911),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasError)
                      TextButton(
                        onPressed: () => _launchGitHubReleases(context),
                        child: const Text(
                          'Open in Browser',
                          style: TextStyle(color: AppColors.accentSky, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Later',
                        style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
