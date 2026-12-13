import 'package:git_touch/core/mvvm/mvvm.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';

/// ViewModel for `GlSearchScreen`: owns the query, the active
/// tab and the results that used to be fields of the screen's
/// `State` (`_activeTab`/`_loading`/`_projects`/`_users`).
///
/// The View keeps only the `TextEditingController` (a pure UI
/// concern) and passes its current text to [search]/[selectTab];
/// both run through [searchCommand], whose action is wrapped in
/// [executeBusy] (the former `_loading` flag is now [isBusy],
/// bound to the loading spinner by an `AnimatedBuilder`).
class GlSearchViewModel extends BaseViewModel {
  final AuthModel auth;

  GlSearchViewModel(this.auth);

  String _query = '';
  String get query => _query;
  set query(String value) {
    setProperty(value, _query, (v) => _query = v);
  }

  int? _activeTab = 0;
  int? get activeTab => _activeTab;
  set activeTab(int? value) {
    setProperty(value, _activeTab, (v) => _activeTab = v);
  }

  List<GitlabProject> _projects = [];
  List<GitlabProject> get projects => _projects;

  List<GitlabUser> _users = [];
  List<GitlabUser> get users => _users;

  late final AsyncRelayCommand searchCommand = AsyncRelayCommand(
    _search,
    onError: (err) => errorMessage = err.toString(),
  );

  /// Runs a search for [keyword] (the controller text, verbatim
  /// as in the original `_query`).
  Future<void> search(String keyword) async {
    query = keyword;
    await searchCommand.execute();
  }

  /// Formerly `_onTabSwitch`: switches tab and re-queries when
  /// either tab has no results yet.
  void selectTab(int? index, String keyword) {
    activeTab = index;
    if (_projects.isEmpty || _users.isEmpty) {
      search(keyword);
    }
  }

  Future<void> _search() async {
    if (isBusy || query.trim().isEmpty) return;

    var keyword = query;
    await executeBusy(() async {
      final projects = await auth
          .fetchGitlabWithPage('/search?scope=projects&search=$keyword');
      final users =
          await auth.fetchGitlabWithPage('/search?scope=users&search=$keyword');
      _projects = [for (var v in projects.data) GitlabProject.fromJson(v)];
      _users = [for (var v in users.data) GitlabUser.fromJson(v)];
      notifyListeners();
    });
  }
}
