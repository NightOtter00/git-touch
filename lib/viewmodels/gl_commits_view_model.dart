import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GlCommitsScreen`: owns the paged fetch that
/// used to be the screen's `fetch:` closure.
class GlCommitsViewModel extends PagedListViewModel<GitlabCommit, int> {
  final AuthModel auth;
  final String id;
  final String? prefix;
  final String? branch;

  GlCommitsViewModel(this.auth, this.id, {this.prefix, this.branch});

  @override
  Future<ListPayload<GitlabCommit, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final res = await auth.fetchGitlabWithPage(
        '/projects/$id/repository/commits?ref_name=$branch&page=$page');
    return ListPayload(
      cursor: res.cursor,
      hasMore: res.hasMore,
      items:
          (res.data as List).map((v) => GitlabCommit.fromJson(v)).toList(),
    );
  }
}
