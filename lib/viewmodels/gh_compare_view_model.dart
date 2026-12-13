import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';

/// ViewModel for `GhComparisonScreen`: owns the REST fetch that
/// used to be the screen's `fetch:` closure.
class GhComparisonViewModel
    extends RefreshViewModel<List<GithubFilesItem>?> {
  final AuthModel auth;
  final String owner;
  final String name;
  final String before;
  final String head;

  GhComparisonViewModel(this.auth, this.owner, this.name, this.before,
      this.head);

  @override
  Future<List<GithubFilesItem>?> fetchData() async {
    final res = await auth.ghClient.getJSON(
        '/repos/$owner/$name/compare/$before...$head',
        convert: (dynamic vs) => GithubComparisonItem.fromJson(vs));
    return res.files;
  }
}
