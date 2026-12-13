import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GlProjectActivityScreen`: owns the paged fetch
/// that used to be the screen's `fetch:` closure.
class GlProjectActivityViewModel
    extends PagedListViewModel<GitlabEvent, int> {
  final AuthModel auth;
  final int id;

  GlProjectActivityViewModel(this.auth, this.id);

  @override
  Future<ListPayload<GitlabEvent, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    // Bugfix: the old closure ignored `page` entirely (no page in the
    // URL, cursor stuck, hasMore always false) so only the first
    // page ever loaded. Use the paged endpoint like other GL lists.
    final res =
        await auth.fetchGitlabWithPage('/projects/$id/events?page=$page');
    final events = (res.data as List)
        .map((v) => GitlabEvent.fromJson(v))
        .toList();
    return ListPayload(
      cursor: res.cursor,
      hasMore: res.hasMore,
      items: events,
    );
  }
}
