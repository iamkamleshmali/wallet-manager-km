import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_manager/features/updater/services/github_update_service.dart';

void main() {
  group('GithubUpdateService.isRemoteVersionHigher', () {
    test('detects major, minor, and patch updates', () {
      expect(GithubUpdateService.isRemoteVersionHigher('1.1.0', '2.0.0'), isTrue);
      expect(GithubUpdateService.isRemoteVersionHigher('1.1.0', '1.2.0'), isTrue);
      expect(GithubUpdateService.isRemoteVersionHigher('1.1.0', '1.1.1'), isTrue);
    });

    test('handles v prefixes, build metadata, prerelease suffixes, and short tags', () {
      expect(GithubUpdateService.isRemoteVersionHigher('1.1.0+3', 'v1.2.0'), isTrue);
      expect(GithubUpdateService.isRemoteVersionHigher('v1.1.0', 'V1.2'), isTrue);
      expect(GithubUpdateService.isRemoteVersionHigher('1.1.0', 'v1.1.0-beta.1'), isFalse);
      expect(GithubUpdateService.isRemoteVersionHigher('1.2.0+5', 'v1.2.0'), isFalse);
    });

    test('returns false for equal or older remote versions', () {
      expect(GithubUpdateService.isRemoteVersionHigher('1.2.0', '1.2.0'), isFalse);
      expect(GithubUpdateService.isRemoteVersionHigher('1.2.1', '1.2.0'), isFalse);
      expect(GithubUpdateService.isRemoteVersionHigher('2.0.0', '1.9.9'), isFalse);
    });
  });
}
