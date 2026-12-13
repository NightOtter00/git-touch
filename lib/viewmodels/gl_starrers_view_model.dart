import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GlStarrersScreen`: owns the paged fetch that
/// used to be the screen's `fetch:` closure.
class GlStarrersViewModel extends PagedListViewModel<GitlabStarrer, int> {
  final AuthModel auth;
  final int id;

  GlStarrersViewModel(this.auth, this.id);

  @override
  Future<ListPayload<GitlabStarrer, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final res = await auth
        .fetchGitlabWithPage('/projects/$id/starrers?page=$page');
    return ListPayload(
      cursor: res.cursor,
      hasMore: res.hasMore,
      items: <GitlabStarrer>[
        for (var v in res.data) GitlabStarrer.fromJson(v),
      ],
    );
  }
}
