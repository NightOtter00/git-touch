import 'package:git_touch/core/mvvm/mvvm.dart';

/// ViewModel for `GistObjectScreen`.
///
/// The original screen had no fetch at all: it only presented the
/// parameters already passed to it (`login`, `id`, `file`, `raw`,
/// `content`), so this ViewModel simply exposes those values.
/// No new fetch is invented here.
class GistObjectViewModel extends BaseViewModel {
  final String login;
  final String id;
  final String file;
  final String? raw;
  final String? content;

  GistObjectViewModel(this.login, this.id, this.file,
      {this.raw, this.content});
}
