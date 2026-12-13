import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GlExploreScreen`: owns the paged fetch that
/// used to be the screen's `fetch:` closure.
class GlExploreViewModel extends PagedListViewModel<GitlabProject, int> {
  final AuthModel auth;

  GlExploreViewModel(this.auth);

  @override
  Future<ListPayload<GitlabProject, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final res = await auth.fetchGitlabWithPage(
        '/projects?order_by=last_activity_at&page=$page');
    return ListPayload(
      cursor: res.cursor,
      hasMore: res.hasMore,
      items: <GitlabProject>[
        for (var v in res.data) GitlabProject.fromJson(v),
      ],
    );
  }
}
