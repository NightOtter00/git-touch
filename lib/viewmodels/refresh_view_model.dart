import 'package:git_touch/core/mvvm/mvvm.dart';

/// ViewModel for single-payload pull-to-refresh screens (a repository
/// detail, a user profile, ...).
///
/// This is the logic that used to live inside
/// `RefreshStatefulScaffold`'s `State` (the `fetch` delegate, the
/// `_data`/`_error` fields and `_refresh`).
///
/// Mutations that used to be `setData(newValue)` calls inside a
/// `bodyBuilder` (star/watch toggles, moderation actions, ...) now
/// go through [setData] from named ViewModel methods/commands, so
/// the View only *binds* — see the concrete ViewModels.
abstract class RefreshViewModel<T> extends BaseViewModel {
  T? _data;
  T? get data => _data;

  /// True until the first payload arrived; the View shows the
  /// loading spinner while this holds (and no error occurred).
  bool get isInitialLoading => _data == null;

  bool _initialized = false;

  late final AsyncRelayCommand refreshCommand = AsyncRelayCommand(
    _refresh,
    onError: (err) => errorMessage = err.toString(),
  );

  /// Repository/service call returning the whole screen payload.
  /// Override in every concrete ViewModel: this body is the code that
  /// used to be the `fetch:` closure in the screen file.
  Future<T> fetchData();

  /// Replaces [data] and notifies listeners — the MVVM replacement
  /// for the `setData` callback the old scaffold passed to
  /// `bodyBuilder`. ViewModel action methods use it after a mutation.
  void setData(T newData) {
    _data = newData;
    notifyListeners();
  }

  /// First-load entry point called once by the owning View's
  /// `initState`. Subsequent calls are no-ops.
  Future<void> initialize() {
    if (_initialized) return Future<void>.value();
    _initialized = true;
    return refreshCommand.execute();
  }

  Future<void> _refresh() async {
    errorMessage = '';
    isBusy = true;
    try {
      _data = await fetchData();
      notifyListeners();
    } finally {
      isBusy = false;
    }
  }
}
