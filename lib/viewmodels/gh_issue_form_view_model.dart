import 'package:git_touch/core/mvvm/mvvm.dart';
import 'package:git_touch/models/auth.dart';
import 'package:github/github.dart';

/// ViewModel for `GhIssueFormScreen`: owns the title/body fields and
/// the create-issue call that used to live in the screen's `State`
/// (`_title`/`_body` + the submit button's `onPressed`).
class GhIssueFormViewModel extends BaseViewModel {
  final AuthModel auth;
  final String owner;
  final String name;

  GhIssueFormViewModel(this.auth, this.owner, this.name);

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

  int? _createdNumber;
  int? get createdNumber => _createdNumber;
  set createdNumber(int? value) {
    setProperty(value, _createdNumber, (v) => _createdNumber = v);
  }

  /// Guarded submit: while running, `canExecute` is false, so a
  /// double-tap cannot create two issues (the old button called
  /// the API directly with no guard).
  late final AsyncRelayCommand submitCommand = AsyncRelayCommand(submit);

  /// Creates the issue via `ghClient`; failures land in
  /// [errorMessage] (via [executeBusy]) so the View can guard its
  /// navigation with `!hasError`, and [createdNumber] keeps the new
  /// issue's number on success.
  Future<void> submit() async {
    await executeBusy(() async {
      final slug = RepositorySlug(owner, name);
      final res = await auth.ghClient.issues
          .create(slug, IssueRequest(title: title, body: body));
      createdNumber = res.number;
    });
  }
}
