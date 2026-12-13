import 'dart:convert';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github.dart';
import 'package:git_touch/models/notification.dart';
import 'package:git_touch/viewmodels/tab_view_model.dart';
import 'package:github/github.dart';

/// ViewModel for `GhNotificationScreen`: owns the per-tab
/// notifications fetch/grouping (plus the issue/PR state query) that
/// used to be the screen's `fetchNotifications` method, and the
/// mark-as-read actions.
///
/// NOTE on [tabCount]: this ViewModel is constructed with 3 tabs,
/// matching the original screen verbatim — unread / participating /
/// all, with `fetchTab` handling `index == 2` (`all=true`) — the
/// `TabView` scaffold renders `tabs.length` segments, so a count of
/// 2 would go out of range on the third tab.
///
/// [TabViewModel] has no `setData`, so the mark-as-read mutations
/// either flip the flag on the cached payload and notify
/// ([markItemAsRead]) or reload the active tab afterwards
/// ([markRepositoryRead] / [markAllRead], via `refreshCommand`).
class GhNotificationViewModel
    extends TabViewModel<Map<String, NotificationGroup>> {
  final AuthModel auth;
  final NotificationModel notificationModel;

  GhNotificationViewModel(this.auth, this.notificationModel) : super(3);

  /// Flips one cached item to read in [groupMap] — the exact map
  /// the View captured in its builder, as the original callback
  /// did — and notifies listeners, replacing the old screen-level
  /// `setState(() => item.unread = false)`. (The `NotificationItem`
  /// widget has already called `markThreadRead` on the API and
  /// invokes this via its `markAsRead` callback.)
  void markItemAsRead(
      Map<String, NotificationGroup> groupMap, String repoKey, int index) {
    final group = groupMap[repoKey];
    if (group == null || index < 0 || index >= group.items.length) return;
    group.items[index].unread = false;
    notifyListeners();
  }

  /// Marks every notification of one repository as read, then
  /// reloads the active tab (the original had this reload as a
  /// commented-out TODO, `_onSwitchTab`).
  Future<void> markRepositoryRead(String fullName) async {
    await auth.ghClient.activity
        .markRepositoryNotificationsRead(RepositorySlug.full(fullName));
    await refreshCommand.execute();
  }

  /// Marks all notifications as read, then reloads the active tab.
  /// Backs the (still commented-out) "mark all as read" action.
  Future<void> markAllRead() async {
    await auth.ghClient.activity.markNotificationsRead();
    await refreshCommand.execute();
  }

  @override
  Future<Map<String, NotificationGroup>> fetchTab(int index) async {
    final ns = await auth.ghClient.getJSON(
      '/notifications?all=${index == 2}&participating=${index == 1}',
      convert: (dynamic vs) =>
          [for (var v in vs) GithubNotificationItem.fromJson(v)],
    );
    if (index == 0) {
      notificationModel.setCount(ns.length);
    }

    Map<String, NotificationGroup> _groupMap = {};

    ns.forEach((item) {
      final repo = item.repository!.fullName ?? ''; // TODO: nullable
      if (_groupMap[repo] == null) {
        _groupMap[repo] = NotificationGroup(repo);
      }

      _groupMap[repo]!.items.add(item);
    });

    if (_groupMap.isNotEmpty) {
      // Fetch state of issues and pull requests over REST.
      // (Was one aliased GraphQL query; REST has no batch endpoint,
      // so distinct subject URLs are deduped and fetched in parallel.)
      final urls = <String>{};
      for (final group in _groupMap.values) {
        for (final item in group.items) {
          final subject = item.subject;
          if (subject != null &&
              (subject.type == 'Issue' || subject.type == 'PullRequest') &&
              subject.url != null) {
            urls.add(subject.url!);
          }
        }
      }
      final states = <String, String>{};
      await Future.wait(urls.map((url) async {
        try {
          final res = await auth.githubApi('GET', url);
          if (res.statusCode != 200) return;
          final json = jsonDecode(res.body) as Map<String, dynamic>;
          final merged = json['merged'] as bool? ?? false;
          final state = merged
              ? 'MERGED'
              : (json['state'] as String?)?.toUpperCase();
          if (state != null) states[url] = state;
        } catch (_) {
          // Keep the default icon for this subject.
        }
      }));
      for (final group in _groupMap.values) {
        for (final item in group.items) {
          final url = item.subject?.url;
          if (url != null && states.containsKey(url)) {
            item.state = states[url];
          }
        }
      }
    }

    return _groupMap;
  }
}
