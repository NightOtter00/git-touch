import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';
import 'package:tuple/tuple.dart';

/// ViewModel for `GlGroupScreen`: owns the fetch that used to be
/// the screen's `fetch:` closure.
class GlGroupViewModel
    extends RefreshViewModel<Tuple2<GitlabGroup, int>> {
  final AuthModel auth;
  final int id;

  GlGroupViewModel(this.auth, this.id);

  @override
  Future<Tuple2<GitlabGroup, int>> fetchData() async {
    final res = await Future.wait([
      auth.fetchGitlab('/groups/$id'),
      auth.fetchGitlabWithPage('/groups/$id/members?per_page=1')
    ]);
    return Tuple2(
      GitlabGroup.fromJson(res[0]),
      (res[1] as DataWithPage).total,
    );
  }
}
