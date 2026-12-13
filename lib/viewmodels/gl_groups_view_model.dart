import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GlGroupsScreenn`: owns the paged fetch that
/// used to be the screen's `fetch:` closure.
class GlGroupsViewModel extends PagedListViewModel<GitlabGroup, int> {
  final AuthModel auth;

  GlGroupsViewModel(this.auth);

  @override
  Future<ListPayload<GitlabGroup, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final res = await auth.fetchGitlabWithPage('/groups?page=$page');
    return ListPayload(
      cursor: res.cursor,
      hasMore: res.hasMore,
      items: <GitlabGroup>[
        for (var v in res.data) GitlabGroup.fromJson(v),
      ],
    );
  }
}
