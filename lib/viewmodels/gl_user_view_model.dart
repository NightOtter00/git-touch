import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';
import 'package:tuple/tuple.dart';

/// ViewModel for `GlUserScreen`: owns the fetch that used to be
/// the screen's `fetch:` closure.
class GlUserViewModel
    extends RefreshViewModel<Tuple2<GitlabUser, Iterable<GitlabProject>>> {
  final AuthModel auth;
  final int? id;

  GlUserViewModel(this.auth, this.id);

  @override
  Future<Tuple2<GitlabUser, Iterable<GitlabProject>>> fetchData() async {
    final _id = id ?? auth.activeAccount!.gitlabId;
    final res = await Future.wait([
      auth.fetchGitlab('/users/$_id'),
      auth.fetchGitlab('/users/$_id/projects'),
    ]);
    return Tuple2(
      GitlabUser.fromJson(res[0]),
      [for (var v in res[1]) GitlabProject.fromJson(v)],
    );
  }
}
