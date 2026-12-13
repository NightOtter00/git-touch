import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';
import 'package:tuple/tuple.dart';

/// ViewModel for `GlProjectScreen`: owns the fetch that used to
/// be the screen's `fetch:` closure.
///
/// The languages map and the member count used to travel inside
/// the payload as lazy `Future`s consumed by `FutureBuilder`s in
/// the View; they are now awaited here and travel as resolved
/// values (the requests are still started up-front, in parallel
/// with the branches request, so the timing is unchanged).
///
/// The README item used to be a `MarkdownViewData`, whose
/// constructor needs a `BuildContext` only to read
/// `ThemeModel.shouldUseMarkdownFlutterView` and pick the
/// markdown-vs-HTML rendering path. That pick now happens here
/// via the injected [ThemeModel] (same read, at fetch time) and
/// the payload carries the resulting `Future<String>`; the View
/// presents it with the same widgets `MarkdownView` uses.
class GlProjectViewModel extends RefreshViewModel<
    Tuple5<GitlabProject, Map<String, double>, int, Future<String>?,
        List<GitlabBranch>>> {
  final AuthModel auth;
  final ThemeModel theme;
  final int id;
  final String? branch;

  GlProjectViewModel(this.auth, this.theme, this.id, {this.branch});

  @override
  Future<
      Tuple5<GitlabProject, Map<String, double>, int, Future<String>?,
          List<GitlabBranch>>> fetchData() async {
    final p =
        await auth.fetchGitlab('/projects/$id?statistics=1').then((res) {
      return GitlabProject.fromJson(res);
    });

    final langFuture =
        auth.fetchGitlab('/projects/$id/languages').then((v) {
      return Map<String, double>.from(v);
    });
    // auth.fetchGitlab('/projects/$id/badges') // badges
    final memberCountFuture = auth
        .fetchGitlabWithPage('/projects/$id/members?per_page=1')
        .then((v) => v.total);

    Future<String>? readmeFuture;
    if (p.readmeUrl != null) {
      final md = () => auth.fetchWithGitlabToken(
          p.readmeUrl!.replaceFirst(r'/blob/', '/raw/'));
      readmeFuture = theme.shouldUseMarkdownFlutterView
          ? md()
          : md().then((md) async {
              // we should get the markdown content, then render it
              // https://gitlab.com/gitlab-org/gitlab/-/issues/16335
              final res = await auth.fetchGitlab('/markdown',
                  isPost: true,
                  body: {
                    'text': md,
                    'gfm': true,
                    'project': '${p.namespace!.name}/${p.name}'
                  });
              return (res['html'] as String).normalizedHtml;
            });
    }

    final branches = await auth
        .fetchGitlab('/projects/$id/repository/branches')
        .then((v) {
      return [for (var branch in v) GitlabBranch.fromJson(branch)];
    });

    final languages = await langFuture;
    final memberCount = await memberCountFuture;

    return Tuple5(p, languages, memberCount, readmeFuture, branches);
  }
}
