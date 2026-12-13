import 'dart:convert';
import 'dart:math';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/viewmodels/long_list_view_model.dart';
import 'package:github/github.dart' as github;

/// ViewModel for `GhIssueScreen` (REST): owns the issue/PR detail
/// fetch, the full timeline fetch and the long-list paging, plus
/// the close/reopen mutation from the trailing actions.
class GhIssueViewModel
    extends LongListViewModel<GhIssueDetail, GhTimelineEvent> {
  final AuthModel auth;
  final String owner;
  final String name;
  final int number;

  GhIssueViewModel(this.auth, this.owner, this.name, this.number);

  List<GhTimelineEvent> _allEvents = [];
  GhIssueDetail? _detail;

  Map<String, dynamic> _asMap(dynamic raw) => raw is Map<String, dynamic>
      ? raw
      : Map<String, dynamic>.from(raw as Map);

  /// Fetches every timeline page (`per_page=100`), stopping at the
  /// first empty/short page. Goes through `ghClient.getJSON` first;
  /// on failure falls back to a raw `auth.githubApi` GET (the
  /// timeline endpoint may need headers `getJSON` does not send).
  Future<List<GhTimelineEvent>> _fetchAllEvents() async {
    final all = <GhTimelineEvent>[];
    var page = 1;
    while (true) {
      final path =
          '/repos/$owner/$name/issues/$number/timeline?per_page=100&page=$page';
      dynamic raw;
      try {
        raw = await auth.ghClient.getJSON(path);
      } catch (_) {
        final res = await auth.githubApi('GET', path);
        raw = json.decode(res.body);
      }
      if (raw is! List || raw.isEmpty) break;
      for (final item in raw) {
        if (item is Map) {
          all.add(GhTimelineEvent.fromJson(_asMap(item)));
        }
      }
      if (raw.length < 100) break;
      page++;
    }
    _allEvents = all;
    return all;
  }

  Future<GhIssueDetail> _fetchDetail() async {
    final issueJson =
        _asMap(await auth.ghClient.getJSON('/repos/$owner/$name/issues/$number'));
    Map<String, dynamic>? pullJson;
    if (issueJson['pull_request'] != null) {
      pullJson = _asMap(
          await auth.ghClient.getJSON('/repos/$owner/$name/pulls/$number'));
    }

    var viewerCanUpdate = false;
    final viewerLogin = auth.activeAccount?.login;
    final user = issueJson['user'];
    final authorLogin = user is Map ? user['login'] as String? : null;
    if (viewerLogin != null && viewerLogin == authorLogin) {
      viewerCanUpdate = true;
    } else if (viewerLogin != null) {
      try {
        final res = await auth.githubApi(
            'GET', '/repos/$owner/$name/collaborators/$viewerLogin/permission');
        if (res.statusCode == 200) {
          final permission =
              (json.decode(res.body) as Map<String, dynamic>?)?['permission'];
          viewerCanUpdate = permission == 'admin' ||
              permission == 'maintain' ||
              permission == 'push';
        }
      } catch (_) {
        viewerCanUpdate = false;
      }
    }

    final detail = GhIssueDetail.fromIssueJson(issueJson,
        pullJson: pullJson, viewerCanUpdate: viewerCanUpdate);
    _detail = detail;
    return detail;
  }

  /// Closes/reopens the issue shown in the trailing actions menu.
  /// Bugfix (kept from the GraphQL version): reload the payload
  /// afterwards (the original never refreshed, so the UI kept
  /// showing the stale open/closed state).
  Future<void> toggleIssueClosed(GhIssueDetail detail) async {
    await auth.ghClient.issues.edit(
        github.RepositorySlug(owner, name),
        number,
        github.IssueRequest(state: detail.closed ? 'open' : 'closed'));
    await refreshCommand.execute();
  }

  @override
  Future<LongListPayload<GhIssueDetail, GhTimelineEvent>> fetchRefresh() async {
    final detail = await _fetchDetail();
    final all = await _fetchAllEvents();
    final leading = all.take(20).toList();
    final trailing =
        all.length > 25 ? all.skip(all.length - 5).toList() : <GhTimelineEvent>[];
    return LongListPayload(
      header: detail,
      totalCount: all.length,
      cursor: leading.length.toString(),
      leadingItems: leading,
      trailingItems: trailing,
    );
  }

  @override
  Future<LongListPayload<GhIssueDetail, GhTimelineEvent>> fetchLoadMore(
      String? cursor) async {
    final detail = _detail ?? await _fetchDetail();
    if (_allEvents.isEmpty) {
      await _fetchAllEvents();
    }
    final all = _allEvents;
    final trailingCount = all.length > 25 ? 5 : 0;
    final offset = int.tryParse(cursor ?? '20') ?? 20;
    final endMax = all.length - trailingCount;
    final start = offset.clamp(0, endMax);
    var end = min(start + 20, endMax);
    if (end < start) end = start;
    final chunk = start >= end ? <GhTimelineEvent>[] : all.sublist(start, end);
    // LongListViewModel only uses leadingItems/totalCount/cursor from
    // the load-more payload; header is the cached detail.
    return LongListPayload(
      header: detail,
      totalCount: all.length,
      cursor: (offset + chunk.length).toString(),
      leadingItems: chunk,
    );
  }
}
