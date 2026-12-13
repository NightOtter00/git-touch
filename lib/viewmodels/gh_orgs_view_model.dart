import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhUserOrganizationScreen`: owns the REST page
/// fetch that used to be the screen's `fetch:` closure.
class GhUserOrganizationViewModel
    extends PagedListViewModel<GithubUserOrganizationItem, int> {
  final AuthModel auth;
  final String login;

  GhUserOrganizationViewModel(this.auth, this.login);

  @override
  Future<ListPayload<GithubUserOrganizationItem, int>> fetchPage(
      int? cursor) async {
    var page = cursor ?? 1;
    final res = await auth.ghClient
        .getJSON<List, List<GithubUserOrganizationItem>>(
      '/users/$login/orgs?page=$page',
      convert: (vs) =>
          [for (var v in vs) GithubUserOrganizationItem.fromJson(v)],
    );
    return ListPayload(
      cursor: page + 1,
      items: res,
      hasMore: res.isNotEmpty,
    );
  }
}
