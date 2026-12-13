import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github.dart';
import 'package:git_touch/models/notification.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhNewsScreen` (reference list migration).
///
/// Besides the page fetch, it owns the unread-notification check
/// that used to be a `Future.microtask` in the screen's `initState`.
class GhNewsViewModel extends PagedListViewModel<GithubEvent, int> {
  final AuthModel auth;
  final NotificationModel notificationModel;

  GhNewsViewModel(this.auth, this.notificationModel);

  @override
  Future<void> initialize() async {
    // Check if there are unread notification items.
    // 1 item is enough since count is not displayed for now.
    Future.microtask(() async {
      var items = await auth.ghClient
          .getJSON('/notifications?per_page=1');

      if (items is List && items.isNotEmpty) {
        notificationModel.setCount(1);
      }
    });
    return super.initialize();
  }

  @override
  Future<ListPayload<GithubEvent, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final login = auth.activeAccount!.login;

    final events = await auth.ghClient.getJSON(
      '/users/$login/received_events?page=$page&per_page=$PAGE_SIZE',
      convert: (dynamic vs) => [for (var v in vs) GithubEvent.fromJson(v)],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: events.length == PAGE_SIZE,
      items: events,
    );
  }
}
