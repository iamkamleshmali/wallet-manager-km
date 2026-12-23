import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/github_release_model.dart';
import '../services/github_update_service.dart';

enum UpdateStatus {
  idle,
  checking,
  updateAvailable,
  upToDate,
  downloading,
  downloaded,
  error,
}

class UpdateState {
  final UpdateStatus status;
  final GithubReleaseModel? release;
  final double downloadProgress; // 0.0 to 1.0
  final int bytesReceived;
  final int totalBytes;
  final String? downloadedFilePath;
  final String? errorMessage;

  const UpdateState({
    this.status = UpdateStatus.idle,
    this.release,
    this.downloadProgress = 0.0,
    this.bytesReceived = 0,
    this.totalBytes = 0,
    this.downloadedFilePath,
    this.errorMessage,
  });

  UpdateState copyWith({
    UpdateStatus? status,
    GithubReleaseModel? release,
    double? downloadProgress,
    int? bytesReceived,
    int? totalBytes,
    String? downloadedFilePath,
    String? errorMessage,
    bool clearError = false,
  }) {
    return UpdateState(
      status: status ?? this.status,
      release: release ?? this.release,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      bytesReceived: bytesReceived ?? this.bytesReceived,
      totalBytes: totalBytes ?? this.totalBytes,
      downloadedFilePath: downloadedFilePath ?? this.downloadedFilePath,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class UpdateNotifier extends StateNotifier<UpdateState> {
  UpdateNotifier() : super(const UpdateState());

  void setRelease(GithubReleaseModel release) {
    if (state.release?.tagName != release.tagName) {
      state = UpdateState(
        status: UpdateStatus.updateAvailable,
        release: release,
      );
    }
  }

  Future<void> checkForUpdate() async {
    state = state.copyWith(status: UpdateStatus.checking, clearError: true);
    try {
      final release = await GithubUpdateService.instance.fetchLatestRelease();
      if (release != null) {
        final needsUpdate = await GithubUpdateService.instance.isUpdateAvailable(release);
        if (needsUpdate && release.apkDownloadUrl != null) {
          state = state.copyWith(
            status: UpdateStatus.updateAvailable,
            release: release,
          );
          return;
        }
      }
      state = state.copyWith(status: UpdateStatus.upToDate);
    } catch (e) {
      state = state.copyWith(
        status: UpdateStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> startDownloadAndInstall() async {
    final release = state.release;
    if (release == null || release.apkDownloadUrl == null) return;

    state = state.copyWith(
      status: UpdateStatus.downloading,
      downloadProgress: 0.0,
      bytesReceived: 0,
      totalBytes: 0,
      clearError: true,
    );

    final filePath = await GithubUpdateService.instance.downloadApk(
      downloadUrl: release.apkDownloadUrl!,
      onProgress: (received, total) {
        if (total > 0) {
          final progress = (received / total).clamp(0.0, 1.0);
          state = state.copyWith(
            downloadProgress: progress,
            bytesReceived: received,
            totalBytes: total,
          );
        }
      },
    );

    if (filePath != null) {
      state = state.copyWith(
        status: UpdateStatus.downloaded,
        downloadedFilePath: filePath,
        downloadProgress: 1.0,
      );
      final installed = await GithubUpdateService.instance.installApk(filePath);
      if (!installed) {
        state = state.copyWith(
          status: UpdateStatus.error,
          errorMessage: 'Could not open Android package installer. Allow "Install unknown apps" or open in browser.',
        );
      }
    } else {
      if (state.status == UpdateStatus.downloading) {
        state = state.copyWith(
          status: UpdateStatus.error,
          errorMessage: 'Failed to download APK. Check internet connection or open in browser.',
        );
      }
    }
  }

  void cancelDownload() {
    GithubUpdateService.instance.cancelDownload();
    state = state.copyWith(
      status: UpdateStatus.updateAvailable,
      downloadProgress: 0.0,
      bytesReceived: 0,
      totalBytes: 0,
      clearError: true,
    );
  }

  Future<void> installExistingDownload() async {
    if (state.downloadedFilePath != null) {
      final installed = await GithubUpdateService.instance.installApk(state.downloadedFilePath!);
      if (!installed) {
        state = state.copyWith(
          status: UpdateStatus.error,
          errorMessage: 'Could not launch installer. Try opening GitHub Releases in browser.',
        );
      }
    }
  }
}

final updateProvider = StateNotifierProvider<UpdateNotifier, UpdateState>((ref) {
  return UpdateNotifier();
});
