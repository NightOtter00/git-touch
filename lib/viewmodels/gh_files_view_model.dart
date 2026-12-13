import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhFilesScreen`: owns the REST page fetch that
/// used to be the screen's `fetch:` closure.
class GhFilesViewModel extends PagedListViewModel<GithubFilesItem, int> {
  final AuthModel auth;
  final String owner;
  final String name;
  final int pullNumber;

  GhFilesViewModel(this.auth, this.owner, this.name, this.pullNumber);

  @override
  Future<ListPayload<GithubFilesItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final res = await auth.ghClient.getJSON<List, List<GithubFilesItem>>(
      '/repos/$owner/$name/pulls/$pullNumber/files?page=$page',
      convert: (vs) => [for (var v in vs) GithubFilesItem.fromJson(v)],
    );
    return ListPayload(
      cursor: page + 1,
      items: res,
      hasMore: res.isNotEmpty,
    );
  }
}
