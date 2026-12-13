import 'dart:convert';
import 'dart:math';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';
import 'package:git_touch/widgets/markdown_view.dart';
import 'package:github/github.dart';
import 'package:tuple/tuple.dart';
import 'package:universal_io/io.dart';

/// ViewModel for `GhRepoScreen`: owns the REST repo fetch, the
/// contributors-count future and the README payload that used to be
/// the screen's `fetch:` closure, plus the star/watch mutations that
/// used to be `setData(...)` calls inside `bodyBuilder`.
///
/// The injected [themeModel] service decides md-vs-html README
/// rendering (via `MarkdownViewData.fromTheme`) instead of a
/// BuildContext, which a ViewModel must never hold.
class GhRepoViewModel
    extends RefreshViewModel<Tuple3<GhRepoDetail, Future<int>, MarkdownViewData>> {
  final AuthModel auth;
  final ThemeModel themeModel;
  final String owner;
  final String name;
  final String? branch;

  GhRepoViewModel(this.auth, this.themeModel, this.owner, this.name,
      this.branch);

  @override
  Future<Tuple3<GhRepoDetail, Future<int>, MarkdownViewData>>
      fetchData() async {
    final ghClient = auth.ghClient;
    final repoJson = (await ghClient.getJSON('/repos/$owner/$name'))
        as Map<String, dynamic>;
    final languagesJson = (await ghClient
            .getJSON('/repos/$owner/$name/languages'))
        as Map<String, dynamic>;
    final languages = languagesJson.entries
        .map((e) => GhLanguageSlice(
            name: e.key, size: (e.value as num).toInt()))
        .toList();
    final languagesTotal =
        languages.fold<int>(0, (sum, slice) => sum + slice.size);

    final String refName =
        branch ?? (repoJson['default_branch'] as String?) ?? 'main';

    Future<GhSubscriptionState> fetchSubscription() async {
      final res = await auth.githubApi(
          'GET', '/user/subscriptions/$owner/$name');
      if (res.statusCode == 200) {
        try {
          final body = json.decode(res.body) as Map<String, dynamic>;
          return body['ignored'] == true
              ? GhSubscriptionState.ignored
              : GhSubscriptionState.subscribed;
        } catch (_) {
          return GhSubscriptionState.subscribed;
        }
      }
      // 404 (and any other non-200): not subscribed.
      return GhSubscriptionState.unsubscribed;
    }

    final results = await Future.wait<Object?>([
      auth.githubCount('/repos/$owner/$name/pulls?state=open'),
      auth.githubCount('/repos/$owner/$name/releases'),
      auth.githubCount('/repos/$owner/$name/projects'),
      auth.githubCount('/repos/$owner/$name/commits?sha=$refName'),
      auth.githubCount('/repos/$owner/$name/git/refs'),
      auth.githubIsOk('GET', '/user/starred/$owner/$name'),
      fetchSubscription(),
    ]);
    final pullsCount = results[0] as int;
    final releasesCount = results[1] as int;
    final projectsCount = results[2] as int;
    final commitsCount = results[3] as int;
    final refsCount = results[4] as int;
    final viewerHasStarred = results[5] as bool;
    final viewerSubscription = results[6] as GhSubscriptionState;

    final issuesCount =
        max(0, (repoJson['open_issues_count'] as int? ?? 0) - pullsCount);

    // Branch names for the picker, capped at 100 by the
    // `per_page=100` query (no pagination beyond that).
    List<String> branchNames = const [];
    try {
      final refsJson = (await ghClient
              .getJSON('/repos/$owner/$name/git/refs/heads?per_page=100'))
          as List<dynamic>;
      branchNames = refsJson
          .whereType<Map<String, dynamic>>()
          .map((e) {
            final ref = e['ref'] as String? ?? '';
            const prefix = 'refs/heads/';
            return ref.startsWith(prefix)
                ? ref.substring(prefix.length)
                : ref;
          })
          .where((b) => b.isNotEmpty)
          .toList();
    } catch (_) {
      branchNames = const [];
    }

    final Future<int> countFuture = ghClient
        .getJSON('/repos/$owner/$name/stats/contributors')
        .then((v) => (v as List).length)
        .catchError((_) => 0);

    final readmeFactory = (String acceptHeader) {
      return () {
        return ghClient.request(
          'GET',
          '/repos/$owner/$name/readme',
          headers: {HttpHeaders.acceptHeader: acceptHeader},
        ).then((res) {
          return res.body;
        }).catchError((err) {
          // 404
          return '';
        });
      };
    };
    final readmeData = MarkdownViewData.fromTheme(
      themeModel,
      md: readmeFactory('application/vnd.github.v3.raw'),
      html: readmeFactory('application/vnd.github.v3.html'),
    );

    final base = GhRepoDetail.fromJson(repoJson);
    final detail = GhRepoDetail(
      owner: base.owner,
      name: base.name,
      fullName: base.fullName,
      description: base.description,
      homepageUrl: base.homepageUrl,
      defaultBranch: base.defaultBranch,
      licenseName: base.licenseName,
      licenseSpdxId: base.licenseSpdxId,
      hasIssuesEnabled: base.hasIssuesEnabled,
      isPrivate: base.isPrivate,
      // REST `watchers_count` mirrors `stargazers_count` on GitHub.
      watchersCount: base.watchersCount,
      stargazersCount: base.stargazersCount,
      forksCount: base.forksCount,
      issuesCount: issuesCount,
      pullRequestsCount: pullsCount,
      releasesCount: releasesCount,
      projectsCount: projectsCount,
      topics: base.topics,
      primaryLanguage: base.primaryLanguage,
      sizeKb: base.sizeKb,
      htmlUrl: base.htmlUrl,
      refName: refName,
      commitsCount: commitsCount,
      refsCount: refsCount,
      branchNames: branchNames,
      languages: languages,
      languagesTotal: languagesTotal,
      viewerSubscription: viewerSubscription,
      viewerHasStarred: viewerHasStarred,
    );

    return Tuple3(detail, countFuture, readmeData);
  }

  /// Applies the watch state chosen in the View's action sheet
  /// (the dialog itself stays in the View).
  Future<void> setWatchState(GhSubscriptionState v) async {
    final data = this.data!;
    final detail = data.item1;
    final activityApi = auth.ghClient.activity;
    switch (v) {
      case GhSubscriptionState.subscribed:
      case GhSubscriptionState.ignored:
        await activityApi.setRepositorySubscription(
          RepositorySlug(detail.owner.login, detail.name),
          subscribed: v == GhSubscriptionState.subscribed,
          ignored: v == GhSubscriptionState.ignored,
        );
        break;
      case GhSubscriptionState.unsubscribed:
        await activityApi.deleteRepositorySubscription(
          RepositorySlug(
            detail.owner.login,
            detail.name,
          ),
        );
        break;
    }

    detail.viewerSubscription = v;
    setData(data);
  }

  /// Stars/un-stars the repository and updates the payload the way
  /// the old `bodyBuilder` `setData(...)` call did.
  Future<void> toggleStar() async {
    final data = this.data!;
    final detail = data.item1;
    final activityApi = auth.ghClient.activity;
    if (detail.viewerHasStarred) {
      await activityApi
          .unstar(RepositorySlug(detail.owner.login, detail.name));
    } else {
      await activityApi
          .star(RepositorySlug(detail.owner.login, detail.name));
    }
    detail.viewerHasStarred = !detail.viewerHasStarred;
    setData(data);
  }
}
