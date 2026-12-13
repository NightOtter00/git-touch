import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhCommits`: owns the REST page fetch that
/// used to be the screen's `fetch:` closure. When [branch] is
/// set it is passed as the `sha` query parameter; otherwise the
/// repository default branch is used by the API.
class GhCommitsViewModel extends PagedListViewModel<GhCommitItem, int> {
  final AuthModel auth;
  final String owner;
  final String name;
  final String? branch;

  GhCommitsViewModel(this.auth, this.owner, this.name, this.branch);

  @override
  Future<ListPayload<GhCommitItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final sha = branch == null ? '' : '&sha=$branch';
    final raw = await auth.ghClient.getJSON<List, List<GhCommitItem>>(
      '/repos/$owner/$name/commits?page=$page$sha',
      convert: (vs) => [
        for (var v in vs) GhCommitItem.fromJson(v as Map<String, dynamic>)
      ],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw,
    );
  }
}
