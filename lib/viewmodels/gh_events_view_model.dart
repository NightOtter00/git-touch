import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhEventsScreen`: owns the REST page fetch that
/// used to be the screen's `fetch:` closure.
class GhEventsViewModel extends PagedListViewModel<GithubEvent, int> {
  final AuthModel auth;
  final String login;

  GhEventsViewModel(this.auth, this.login);

  @override
  Future<ListPayload<GithubEvent, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final events = await auth.ghClient.getJSON(
        '/users/$login/events?page=$page&per_page=$PAGE_SIZE',
        convert: (dynamic vs) =>
            [for (var v in vs) GithubEvent.fromJson(v)]);
    return ListPayload(
      cursor: page + 1,
      hasMore: events.length == PAGE_SIZE,
      items: events,
    );
  }
}
