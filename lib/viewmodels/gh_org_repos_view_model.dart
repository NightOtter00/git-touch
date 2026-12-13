import 'package:git_touch/models/auth.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';
import 'package:github/github.dart';

/// ViewModel for `GhOrgReposScreen`: owns the REST page fetch
/// that used to be the screen's `fetch:` closure.
class GhOrgReposViewModel extends PagedListViewModel<Repository, int> {
  final AuthModel auth;
  final String owner;

  GhOrgReposViewModel(this.auth, this.owner);

  @override
  Future<ListPayload<Repository, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final rs = await auth.ghClient.getJSON<List, List<Repository>>(
      '/orgs/$owner/repos?sort=updated&page=$page',
      convert: (vs) => [for (var v in vs) Repository.fromJson(v)],
    );
    return ListPayload(
      cursor: page + 1,
      items: rs,
      hasMore: rs.isNotEmpty, // TODO:
    );
  }
}
