import 'package:git_touch/core/mvvm/mvvm.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/code.dart';
import 'package:git_touch/models/theme.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// ViewModel for `SettingsScreen`.
///
/// Holds only references to the three injected models (no
/// `BuildContext`): delegated read properties for the rows, the
/// version lookups that used to be `.then(...)` chains inside
/// `FutureBuilder`s, and the guarded theme/locale writes. Forwarding
/// all three models' notifications makes the View's
/// `AnimatedBuilder(animation: viewModel)` rebuild when brightness,
/// theme, markdown engine, code theme or the active account change.
/// The confirm/action dialogs themselves stay in the View (they need
/// a context); they call the methods below.
class SettingsViewModel extends BaseViewModel {
  final AuthModel auth;
  final ThemeModel theme;
  final CodeModel code;

  SettingsViewModel(this.auth, this.theme, this.code) {
    auth.addListener(_forward);
    theme.addListener(_forward);
    code.addListener(_forward);
  }

  void _forward() {
    notifyListeners();
  }

  @override
  void dispose() {
    auth.removeListener(_forward);
    theme.removeListener(_forward);
    code.removeListener(_forward);
    super.dispose();
  }

  String? get platform => auth.activeAccount?.platform;
  String? get login => auth.activeAccount?.login;
  String? get domain => auth.activeAccount?.domain;
  int? get brightnessValue => theme.brighnessValue;
  int? get markdownValue => theme.markdown;
  String get codeFontFamily => code.fontFamily;
  int get codeFontSize => code.fontSize;

  // Bugfix: these futures were created inside `build()` (via
  // `FutureBuilder(future: _viewModel.gitlabVersion())`), so every
  // rebuild re-fetched them. Cache one future per ViewModel
  // instance — a VM is created per screen visit and per account
  // (switching account reloads the whole app via rootKey).
  late final Future<String> gitlabVersionFuture = gitlabVersion();
  late final Future<String> appVersionFuture = appVersion();

  Future<String> gitlabVersion() async {
    final v = await auth.fetchGitlab('/version');
    final version = v['version'];
    return version == null ? '' : version.toString();
  }

  Future<String> appVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  Future<void> setBrightness(int v) async {
    if (theme.brighnessValue == v) return;
    await theme.setBrightness(v);
  }

  Future<void> setMarkdown(int v) async {
    if (theme.markdown == v) return;
    await theme.setMarkdown(v);
  }
}
