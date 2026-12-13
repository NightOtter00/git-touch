import 'package:git_touch/core/mvvm/mvvm.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/gitlab.dart';

/// ViewModel for `GlIssueFormScreen`: owns the title/body fields
/// and the submit call that used to live in the screen's State.
/// Navigation after a successful submit stays in the View.
class GlIssueFormViewModel extends BaseViewModel {
  final AuthModel auth;
  final int id;

  GlIssueFormViewModel(this.auth, this.id);

  String _title = '';
  String get title => _title;
  set title(String value) {
    setProperty(value, _title, (v) => _title = v);
  }

  String _body = '';
  String get body => _body;
  set body(String value) {
    setProperty(value, _body, (v) => _body = v);
  }

  GitlabIssue? _createdIssue;
  GitlabIssue? get createdIssue => _createdIssue;

  late final AsyncRelayCommand submitCommand = AsyncRelayCommand(submit);

  Future<void> submit() async {
    await executeBusy(() async {
      _createdIssue = await auth.fetchGitlab(
        '/projects/$id/issues',
        isPost: true,
        body: {'description': _body, 'title': _title},
      ).then((v) {
        return GitlabIssue.fromJson(v);
      });
    });
  }
}
