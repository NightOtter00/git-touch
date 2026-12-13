import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhFollowers`: owns the REST page fetch that
/// used to be the screen's `fetch:` closure.
class GhFollowersViewModel extends PagedListViewModel<GhUserItem, int> {
  final AuthModel auth;
  final String login;

  GhFollowersViewModel(this.auth, this.login);

  @override
  Future<ListPayload<GhUserItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final raw = await auth.ghClient.getJSON<List, List<GhUserItem>>(
      '/users/$login/followers?page=$page',
      convert: (vs) => [
        for (var v in vs) GhUserItem.fromJson(v as Map<String, dynamic>)
      ],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw,
    );
  }
}

/// ViewModel for `GhFollowing`: owns the REST page fetch that
/// used to be the screen's `fetch:` closure.
class GhFollowingViewModel extends PagedListViewModel<GhUserItem, int> {
  final AuthModel auth;
  final String login;

  GhFollowingViewModel(this.auth, this.login);

  @override
  Future<ListPayload<GhUserItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final raw = await auth.ghClient.getJSON<List, List<GhUserItem>>(
      '/users/$login/following?page=$page',
      convert: (vs) => [
        for (var v in vs) GhUserItem.fromJson(v as Map<String, dynamic>)
      ],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw,
    );
  }
}

/// ViewModel for `GhMembers`: owns the REST page fetch that
/// used to be the screen's `fetch:` closure.
class GhMembersViewModel extends PagedListViewModel<GhUserItem, int> {
  final AuthModel auth;
  final String login;

  GhMembersViewModel(this.auth, this.login);

  @override
  Future<ListPayload<GhUserItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final raw = await auth.ghClient.getJSON<List, List<GhUserItem>>(
      '/orgs/$login/members?page=$page',
      convert: (vs) => [
        for (var v in vs) GhUserItem.fromJson(v as Map<String, dynamic>)
      ],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw,
    );
  }
}

/// ViewModel for `GhWachers`: owns the REST page fetch that
/// used to be the screen's `fetch:` closure.
class GhWachersViewModel extends PagedListViewModel<GhUserItem, int> {
  final AuthModel auth;
  final String owner;
  final String name;

  GhWachersViewModel(this.auth, this.owner, this.name);

  @override
  Future<ListPayload<GhUserItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final raw = await auth.ghClient.getJSON<List, List<GhUserItem>>(
      '/repos/$owner/$name/subscribers?page=$page',
      convert: (vs) => [
        for (var v in vs) GhUserItem.fromJson(v as Map<String, dynamic>)
      ],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw,
    );
  }
}

/// ViewModel for `GhStargazers`: owns the REST page fetch that
/// used to be the screen's `fetch:` closure.
class GhStargazersViewModel extends PagedListViewModel<GhUserItem, int> {
  final AuthModel auth;
  final String owner;
  final String name;

  GhStargazersViewModel(this.auth, this.owner, this.name);

  @override
  Future<ListPayload<GhUserItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final raw = await auth.ghClient.getJSON<List, List<GhUserItem>>(
      '/repos/$owner/$name/stargazers?page=$page',
      convert: (vs) => [
        for (var v in vs) GhUserItem.fromJson(v as Map<String, dynamic>)
      ],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw,
    );
  }
}
