import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhGistsScreen`: owns the REST page fetch
/// that used to be the screen's `fetch:` closure.
class GhGistsViewModel extends PagedListViewModel<GhGistItem, int> {
  final AuthModel auth;
  final String login;

  GhGistsViewModel(this.auth, this.login);

  @override
  Future<ListPayload<GhGistItem, int>> fetchPage(int? cursor) async {
    final page = cursor ?? 1;
    final raw = await auth.ghClient
        .getJSON('/users/$login/gists?page=$page&per_page=$PAGE_SIZE');
    final items = [
      for (var v in raw) GhGistItem.fromJson(v as Map<String, dynamic>)
    ];
    return ListPayload(
      cursor: page + 1,
      items: items,
      hasMore: raw.length == PAGE_SIZE,
    );
  }
}
