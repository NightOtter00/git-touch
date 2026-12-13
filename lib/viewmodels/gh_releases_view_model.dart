import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GhReleasesScreen`: owns the REST page fetch
/// that used to be the screen's `fetch:` closure.
class GhReleasesViewModel extends PagedListViewModel<GhReleaseItem, int> {
  final AuthModel auth;
  final String owner;
  final String name;

  GhReleasesViewModel(this.auth, this.owner, this.name);

  @override
  Future<ListPayload<GhReleaseItem, int>> fetchPage(int? cursor) async {
    var page = cursor ?? 1;
    final raw = await auth.ghClient.getJSON<List, List<GhReleaseItem>>(
      '/repos/$owner/$name/releases?page=$page',
      convert: (vs) => [
        for (var v in vs) GhReleaseItem.fromJson(v as Map<String, dynamic>)
      ],
    );
    return ListPayload(
      cursor: page + 1,
      hasMore: raw.length == PAGE_SIZE,
      items: raw,
    );
  }
}
