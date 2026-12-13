import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';

/// ViewModel for `GlTodosScreen`: owns the fetch that used to be
/// the screen's `fetch:` closure.
class GlTodosViewModel extends RefreshViewModel<Iterable<GitlabTodo>> {
  final AuthModel auth;

  GlTodosViewModel(this.auth);

  @override
  Future<Iterable<GitlabTodo>> fetchData() async {
    final vs = await auth.fetchGitlab('/todos');
    return (vs as List).map((v) => GitlabTodo.fromJson(v));
  }
}
