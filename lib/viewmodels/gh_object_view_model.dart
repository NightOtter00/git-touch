import 'package:git_touch/models/auth.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';
import 'package:github/github.dart';

/// ViewModel for `GhObjectScreen`: owns the contents fetch that used
/// to be the screen's `fetch:` closure (image shortcut included).
class GhObjectViewModel extends RefreshViewModel<RepositoryContents> {
  final AuthModel auth;
  final String owner;
  final String name;
  final String ref;
  final String? path;
  final String? raw;

  GhObjectViewModel(this.auth, this.owner, this.name, this.ref,
      {this.path, this.raw});

  @override
  Future<RepositoryContents> fetchData() async {
    // Do not request again for images
    if (path != null &&
        raw != null &&
        ['png', 'jpg', 'jpeg', 'gif', 'webp'].contains(path!.ext)) {
      return RepositoryContents(
        file: GitHubFile(downloadUrl: raw, content: ''),
      );
    }

    final suffix = path == null ? '' : '/$path';
    final res = await auth.ghClient.repositories
        .getContents(RepositorySlug(owner, name), suffix, ref: ref);
    if (res.isDirectory) {
      res.tree!.sort((a, b) {
        return sortByKey('dir', a.type, b.type);
      });
    }
    return res;
  }
}
