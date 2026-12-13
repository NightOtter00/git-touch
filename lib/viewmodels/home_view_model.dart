import 'package:git_touch/core/mvvm/mvvm.dart';
import 'package:git_touch/models/account.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/notification.dart';
import 'package:github/github.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

/// Result of [HomeViewModel.checkLatestRelease]. Dart 2.12 has no
/// records, hence this small holder instead of a tuple/extension.
class LatestReleaseInfo {
  final bool hasUpdate;
  final String? url;
  const LatestReleaseInfo({required this.hasUpdate, this.url});
}

/// ViewModel for `Home` (the tab shell).
///
/// Delegates `platform`/`login`/`activeTab` to [AuthModel] and the
/// notification badge count to [NotificationModel], forwarding the
/// change notifications of BOTH models so the View's
/// `AnimatedBuilder(animation: viewModel)` rebuilds on either. The
/// update check keeps
/// the old `initState` fetch/comparison logic but returns a plain
/// [LatestReleaseInfo]; the confirm dialog and the store/browser
/// navigation (which need a `BuildContext`) stay in the View.
class HomeViewModel extends BaseViewModel {
  final AuthModel auth;
  final NotificationModel notificationModel;

  HomeViewModel(this.auth, this.notificationModel) {
    auth.addListener(_forward);
    notificationModel.addListener(_forward);
  }

  void _forward() {
    notifyListeners();
  }

  @override
  void dispose() {
    auth.removeListener(_forward);
    notificationModel.removeListener(_forward);
    super.dispose();
  }

  Account? get activeAccount => auth.activeAccount;

  /// Active platform, or `null` when there is no usable account.
  /// Bugfix: accounts persisted by older builds for the removed
  /// platforms (Bitbucket/Gitee/Gogs/Gitea) used to fall through every
  /// switch in the View (null tab screen, empty navigation items,
  /// `activeTab` out of range). They now land on the login screen.
  String? get platform {
    final p = auth.activeAccount?.platform;
    if (p == PlatformType.github || p == PlatformType.gitlab) {
      return p;
    }
    return null;
  }
  String? get login => auth.activeAccount?.login;
  int get activeTab => auth.activeTab;
  int get notificationCount => notificationModel.count;

  Future<void> selectTab(int index) async {
    await auth.setActiveTab(index);
  }

  /// Old `initState` logic, minus the dialog/navigation: fetch the
  /// latest `git-touch/git-touch` release, compare its version with
  /// the running app version, and report whether an update exists
  /// (plus the release `htmlUrl` to open when it does).
  Future<LatestReleaseInfo> checkLatestRelease() async {
    final latest = await GitHub()
        .repositories
        .getLatestRelease(RepositorySlug.full('git-touch/git-touch'));
    final current =
        await PackageInfo.fromPlatform().then((value) => value.version);
    if (Version.parse(latest.tagName!.substring(1))
            .compareTo(Version.parse(current)) ==
        1) {
      return LatestReleaseInfo(hasUpdate: true, url: latest.htmlUrl);
    }
    return const LatestReleaseInfo(hasUpdate: false);
  }
}
