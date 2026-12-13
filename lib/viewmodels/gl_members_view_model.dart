import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GlMembersScreen`: owns the paged fetch that
/// used to be the screen's `fetch:` closure.
class GlMembersViewModel extends PagedListViewModel<GitlabUser, int> {
  final AuthModel auth;
  final int id;
  final String type;

  GlMembersViewModel(this.auth, this.id, this.type);

  @override
  Future<ListPayload<GitlabUser, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final res =
        await auth.fetchGitlabWithPage('/$type/$id/members?page=$page');
    return ListPayload(
      cursor: res.cursor,
      hasMore: res.hasMore,
      items: <GitlabUser>[
        for (var v in res.data) GitlabUser.fromJson(v),
      ],
    );
  }
}
