import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GlMergeRequestsScreen`: owns the paged fetch
/// that used to be the screen's `fetch:` closure.
class GlMergeRequestsViewModel
    extends PagedListViewModel<GitlabIssue, int> {
  final AuthModel auth;
  final String id;
  final String? prefix;

  GlMergeRequestsViewModel(this.auth, this.id, {this.prefix});

  @override
  Future<ListPayload<GitlabIssue, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final res = await auth.fetchGitlabWithPage(
        '/projects/$id/merge_requests?state=opened&page=$page');
    return ListPayload(
      cursor: res.cursor,
      hasMore: res.hasMore,
      items:
          (res.data as List).map((v) => GitlabIssue.fromJson(v)).toList(),
    );
  }
}
