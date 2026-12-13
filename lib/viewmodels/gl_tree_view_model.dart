import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// ViewModel for `GlTreeScreen`: owns the paged fetch that used
/// to be the screen's `fetch:` closure. The View reads
/// `auth.activeAccount!.domain` from [auth] for download URLs.
class GlTreeViewModel extends PagedListViewModel<GitlabTreeItem, int> {
  final AuthModel auth;
  final int id;
  final String ref;
  final String? path;

  GlTreeViewModel(this.auth, this.id, this.ref, {this.path});

  @override
  Future<ListPayload<GitlabTreeItem, int>> fetchPage(int? cursor) async {
    final uri = Uri(
      path: '/projects/$id/repository/tree',
      queryParameters: {
        'ref': ref,
        'page': cursor?.toString(),
        ...(path == null ? {} : {'path': path})
      },
    );
    final res = await auth.fetchGitlabWithPage(uri.toString());
    return ListPayload(
      cursor: res.cursor,
      hasMore: res.hasMore,
      items: [for (var v in res.data) GitlabTreeItem.fromJson(v)],
    );
  }
}
