import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';

/// ViewModel for `GlCommitScreen`: owns the diff fetch that used
/// to be the screen's `_query`/`fetch:` closure.
class GlCommitViewModel extends RefreshViewModel<List<GitlabDiff>> {
  final AuthModel auth;
  final String id;
  final String? sha;

  GlCommitViewModel(this.auth, this.id, {this.sha});

  @override
  Future<List<GitlabDiff>> fetchData() async {
    final res = await auth
        .fetchGitlabWithPage('/projects/$id/repository/commits/$sha/diff');
    return (res.data as List).map((v) => GitlabDiff.fromJson(v)).toList();
  }
}
