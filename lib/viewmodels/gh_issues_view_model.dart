import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhIssuesScreen`: owns the REST page fetch that
/// used to be the screen's `fetch:` closure. The `/issues`
/// endpoint also returns pull requests, so PRs are filtered out
/// on the raw payload (`pull_request != null`).
class GhIssuesViewModel extends PagedListViewModel<GhIssueItem, int> {
  final AuthModel auth;
  final String owner;
  final String name;

  GhIssuesViewModel(this.auth, this.owner, this.name);

  @override
  Future<ListPayload<GhIssueItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final raw = (await auth.ghClient.getJSON(
      '/repos/$owner/$name/issues?state=open&sort=updated&direction=desc&page=$page&per_page=$PAGE_SIZE',
    )) as List;
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw
          .whereType<Map<String, dynamic>>()
          .where((v) => v['pull_request'] == null)
          .map(GhIssueItem.fromJson)
          .toList(),
    );
  }
}
