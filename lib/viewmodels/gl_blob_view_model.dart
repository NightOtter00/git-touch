import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';

/// ViewModel for `GlBlobScreen`: owns the fetch that used to be
/// the screen's `fetch:` closure.
class GlBlobViewModel extends RefreshViewModel<GitlabBlob> {
  final AuthModel auth;
  final int id;
  final String ref;
  final String? path;

  GlBlobViewModel(this.auth, this.id, this.ref, {this.path});

  @override
  Future<GitlabBlob> fetchData() async {
    final res = await auth.fetchGitlab(
        '/projects/$id/repository/files/${path!.urlencode}?ref=$ref');
    return GitlabBlob.fromJson(res);
  }
}
