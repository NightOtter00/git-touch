import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';
import 'package:tuple/tuple.dart';

/// ViewModel for `GlIssueScreen`: owns the fetch that used to be
/// the screen's `fetch:` closure.
class GlIssueViewModel extends RefreshViewModel<
    Tuple3<GitlabTodoTarget, Iterable<GitlabIssueNote>, List?>> {
  final AuthModel auth;
  final int projectId;
  final int iid;
  final bool isMr;

  GlIssueViewModel(this.auth, this.projectId, this.iid, {this.isMr = false});

  @override
  Future<Tuple3<GitlabTodoTarget, Iterable<GitlabIssueNote>, List?>>
      fetchData() async {
    final type = isMr ? 'merge_requests' : 'issues';
    final items = await Future.wait([
      auth.fetchGitlab('/projects/$projectId/$type/$iid'),
      auth.fetchGitlab('/projects/$projectId/$type/$iid/notes?sort=asc'),
      auth.fetchGitlab('/projects/$projectId/$type/$iid/award_emoji'),
    ]);
    return Tuple3(
      GitlabTodoTarget.fromJson(items[0]),
      (items[1] as List).map((v) => GitlabIssueNote.fromJson(v)),
      items[2] as List?,
    );
  }
}
