import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhContributorsScreen`: owns the REST page fetch
/// that used to be the screen's `fetch:` closure.
class GhContributorsViewModel
    extends PagedListViewModel<GithubContributorItem, int> {
  final AuthModel auth;
  final String owner;
  final String name;

  GhContributorsViewModel(this.auth, this.owner, this.name);

  @override
  Future<ListPayload<GithubContributorItem, int>> fetchPage(
      int? cursor) async {
    var page = cursor ?? 1;
    final res = await auth.ghClient
        .getJSON<List, List<GithubContributorItem>>(
      '/repos/$owner/$name/contributors?page=$page',
      convert: (vs) =>
          [for (var v in vs) GithubContributorItem.fromJson(v)],
    );
    return ListPayload(
      cursor: page + 1,
      items: res,
      hasMore: res.isNotEmpty,
    );
  }
}
