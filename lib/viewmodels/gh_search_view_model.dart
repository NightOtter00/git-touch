import 'package:git_touch/core/mvvm/mvvm.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/utils/utils.dart';

/// ViewModel for `GhSearchScreen`: owns the query, the active tab
/// and the per-tab results that used to be fields of the screen's
/// `State` (`_keyword`/`_activeTab`/`_payloads`/`_loading`).
///
/// The View keeps only the `TextEditingController` (a pure UI
/// concern) and passes its current text to [search]/[selectTab];
/// both run through [searchCommand], whose action is wrapped in
/// [executeBusy] (the former `_loading` flag is now [isBusy]).
/// There is no pagination in the original screen: one search round
/// fills all three tabs at once, and that behaviour is kept.
/// (Migrated from GraphQL search to REST `/search/*` endpoints.)
class GhSearchViewModel extends BaseViewModel {
  final AuthModel auth;

  GhSearchViewModel(this.auth);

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

  List<GhRepoItem> _repos = [];
  List<GhRepoItem> get repos => _repos;

  List<GhUserItem> _users = [];
  List<GhUserItem> get users => _users;

  List<GhIssueItem> _issues = [];
  List<GhIssueItem> get issues => _issues;

  bool _tabIsEmpty(int? tab) {
    switch (tab) {
      case 0:
        return _repos.isEmpty;
      case 1:
        return _users.isEmpty;
      default:
        return _issues.isEmpty;
    }
  }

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
  /// the newly selected tab has no results yet.
  void selectTab(int? index, String keyword) {
    activeTab = index;
    if (_tabIsEmpty(_activeTab)) {
      search(keyword);
    }
  }

  List<T> _mapItems<T>(dynamic raw, T Function(Map<String, dynamic>) fromJson) {
    return (raw as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(fromJson)
        .toList();
  }

  Future<void> _search() async {
    if (isBusy || query.trim().isEmpty) return;

    await executeBusy(() async {
      final q = Uri.encodeQueryComponent(query);
      final results = await Future.wait([
        auth.ghClient.getJSON('/search/repositories?q=$q&per_page=$PAGE_SIZE'),
        auth.ghClient.getJSON('/search/users?q=$q&per_page=$PAGE_SIZE'),
        // No is:issue qualifier: the GraphQL version searched
        // ISSUE_AND_PULL_REQUEST, i.e. both issues and PRs.
        auth.ghClient.getJSON('/search/issues?q=$q&per_page=$PAGE_SIZE'),
      ]);
      _repos = _mapItems(
          (results[0] as Map<String, dynamic>)['items'], GhRepoItem.fromJson);
      _users = _mapItems(
          (results[1] as Map<String, dynamic>)['items'], GhUserItem.fromJson);
      _issues = _mapItems((results[2] as Map<String, dynamic>)['items'],
          GhIssueItem.fromJson);
      notifyListeners();
    });
  }
}
