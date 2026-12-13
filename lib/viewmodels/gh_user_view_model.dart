import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';

/// ViewModel for `GhViewer` (the "me" screen in `gh_user.dart`):
/// owns the viewer query that used to be its `fetch:` closure.
class GhViewerViewModel extends RefreshViewModel<GhUserProfile?> {
  final AuthModel auth;

  GhViewerViewModel(this.auth);

  @override
  Future<GhUserProfile?> fetchData() async {
    final base = await auth.ghClient
        .getJSON<Map<String, dynamic>, GhUserProfile>(
      '/user',
      convert: (v) => GhUserProfile.fromJson(v),
    );
    final starredCount = await auth.githubCount('/user/starred');
    final repos = await auth.ghClient.getJSON<List, List<GhRepoItem>>(
      '/user/repos?sort=updated&per_page=100',
      convert: (vs) => [
        for (var v in vs) GhRepoItem.fromJson(v)
      ],
    );
    repos.sort((a, b) => b.starCount.compareTo(a.starCount));
    return GhUserProfile(
      login: base.login,
      name: base.name,
      avatarUrl: base.avatarUrl,
      bio: base.bio,
      company: base.company,
      location: base.location,
      email: base.email,
      websiteUrl: base.websiteUrl,
      createdAt: base.createdAt,
      htmlUrl: base.htmlUrl,
      type: base.type,
      publicRepos: base.publicRepos,
      followers: base.followers,
      following: base.following,
      publicMembers: base.publicMembers,
      starredCount: starredCount,
      viewerIsFollowing: base.viewerIsFollowing,
      viewerCanFollow: base.viewerCanFollow,
      displayRepos: repos.take(6).toList(),
    );
  }
}

/// ViewModel for `GhUser` (a user/organization profile): owns the
/// user query plus the follow/unfollow mutation that used to be a
/// `setData(...)` call inside `bodyBuilder`.
class GhUserViewModel extends RefreshViewModel<GhUserProfile?> {
  final AuthModel auth;
  final String login;

  GhUserViewModel(this.auth, this.login);

  @override
  Future<GhUserProfile?> fetchData() async {
    final base = await auth.ghClient
        .getJSON<Map<String, dynamic>, GhUserProfile>(
      '/users/$login',
      convert: (v) => GhUserProfile.fromJson(v),
    );
    if (base.isOrganization) {
      final repos = await auth.ghClient.getJSON<List, List<GhRepoItem>>(
        '/orgs/$login/repos?sort=updated&per_page=100',
        convert: (vs) => [
          for (var v in vs) GhRepoItem.fromJson(v)
        ],
      );
      repos.sort((a, b) => b.starCount.compareTo(a.starCount));
      return GhUserProfile(
        login: base.login,
        name: base.name,
        avatarUrl: base.avatarUrl,
        bio: base.bio,
        company: base.company,
        location: base.location,
        email: base.email,
        websiteUrl: base.websiteUrl,
        createdAt: base.createdAt,
        htmlUrl: base.htmlUrl,
        type: base.type,
        publicRepos: base.publicRepos,
        followers: base.followers,
        following: base.following,
        publicMembers: base.publicMembers,
        starredCount: 0,
        viewerIsFollowing: false,
        viewerCanFollow: false,
        displayRepos: repos.take(6).toList(),
      );
    }
    final starredCount = await auth.githubCount('/users/$login/starred');
    final repos = await auth.ghClient.getJSON<List, List<GhRepoItem>>(
      '/users/$login/repos?per_page=100',
      convert: (vs) => [
        for (var v in vs) GhRepoItem.fromJson(v)
      ],
    );
    repos.sort((a, b) => b.starCount.compareTo(a.starCount));
    final viewerLogin = auth.activeAccount?.login;
    final viewerCanFollow = login != viewerLogin;
    final viewerIsFollowing = viewerCanFollow &&
        await auth.githubIsOk('GET', '/user/following/$login');
    return GhUserProfile(
      login: base.login,
      name: base.name,
      avatarUrl: base.avatarUrl,
      bio: base.bio,
      company: base.company,
      location: base.location,
      email: base.email,
      websiteUrl: base.websiteUrl,
      createdAt: base.createdAt,
      htmlUrl: base.htmlUrl,
      type: base.type,
      publicRepos: base.publicRepos,
      followers: base.followers,
      following: base.following,
      publicMembers: base.publicMembers,
      starredCount: starredCount,
      viewerIsFollowing: viewerIsFollowing,
      viewerCanFollow: viewerCanFollow,
      displayRepos: repos.take(6).toList(),
    );
  }

  /// Follows/un-follows the user and updates the payload the way the
  /// old `setData(...)` call in `bodyBuilder` did.
  Future<void> toggleFollow() async {
    final data = this.data!;
    if (data.viewerIsFollowing) {
      await auth.ghClient.users.unfollowUser(data.login);
    } else {
      await auth.ghClient.users.followUser(data.login);
    }
    setData(data.copyWith(viewerIsFollowing: !data.viewerIsFollowing));
  }
}
