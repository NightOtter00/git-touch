import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhRepos`: owns the REST page fetch that used
/// to be the screen's `fetch:` closure.
class GhReposViewModel extends PagedListViewModel<GhRepoItem, int> {
  final AuthModel auth;
  final String login;

  GhReposViewModel(this.auth, this.login);

  @override
  Future<ListPayload<GhRepoItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final raw = await auth.ghClient.getJSON<List, List<GhRepoItem>>(
      '/users/$login/repos?sort=updated&page=$page',
      convert: (vs) => [
        for (var v in vs) GhRepoItem.fromJson(v as Map<String, dynamic>)
      ],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw,
    );
  }
}

/// ViewModel for `GhStars`: owns the REST page fetch that used
/// to be the screen's `fetch:` closure.
class GhStarsViewModel extends PagedListViewModel<GhRepoItem, int> {
  final AuthModel auth;
  final String login;

  GhStarsViewModel(this.auth, this.login);

  @override
  Future<ListPayload<GhRepoItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final raw = await auth.ghClient.getJSON<List, List<GhRepoItem>>(
      '/users/$login/starred?page=$page',
      convert: (vs) => [
        for (var v in vs) GhRepoItem.fromJson(v as Map<String, dynamic>)
      ],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw,
    );
  }
}
