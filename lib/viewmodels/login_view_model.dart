import 'package:git_touch/core/mvvm/mvvm.dart';
import 'package:git_touch/models/account.dart';
import 'package:git_touch/models/auth.dart';

/// ViewModel for `LoginScreen`.
///
/// Owns every `AuthModel` call that used to live in the screen's
/// callbacks (select/remove account, the four login flows and the
/// GitHub OAuth redirect). The View keeps only what needs a
/// `BuildContext` — `TextEditingController`s, confirm/action dialogs
/// and `showError` — and binds to the delegated properties below
/// through `AnimatedBuilder(animation: viewModel)`. Errors are NOT
/// swallowed here: the login methods rethrow so the View can show
/// them in its `catch` block, exactly as before.
class LoginViewModel extends BaseViewModel {
  final AuthModel auth;

  LoginViewModel(this.auth) {
    auth.addListener(_forward);
  }

  void _forward() {
    notifyListeners();
  }

  @override
  void dispose() {
    auth.removeListener(_forward);
    super.dispose();
  }

  List<Account>? get accounts => auth.accounts;
  Account? get activeAccount => auth.activeAccount;
  int? get activeAccountIndex => auth.activeAccountIndex;
  bool get isLoadingAuth => auth.loading;

  late final AsyncRelayCommandWithParam<int> selectAccountCommand =
      AsyncRelayCommandWithParam<int>(
    _selectAccount,
    onError: (err) => errorMessage = err.toString(),
  );

  Future<void> _selectAccount(int index) async {
    await auth.setActiveAccountAndReload(index);
  }

  Future<void> removeAccount(int index) async {
    await auth.removeAccount(index);
  }

  Future<void> loginWithToken(String token) async {
    await auth.loginWithToken(token);
  }

  Future<void> loginToGitlab(String domain, String token) async {
    await auth.loginToGitlab(domain, token);
  }

  void redirectToGithubOauth(bool publicOnly) {
    auth.redirectToGithubOauth(publicOnly);
  }
}
