import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';

/// ViewModel for `GhGistsFilesScreen`: owns the REST fetch
/// that used to be the screen's `fetch:` closure.
class GhGistsFilesViewModel extends RefreshViewModel<GhGistItem> {
  final AuthModel auth;
  final String login;
  final String id;

  GhGistsFilesViewModel(this.auth, this.login, this.id);

  @override
  Future<GhGistItem> fetchData() async {
    final json = await auth.ghClient.getJSON('/gists/$id');
    return GhGistItem.fromJson(json as Map<String, dynamic>);
  }
}
