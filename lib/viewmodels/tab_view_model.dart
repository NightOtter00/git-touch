import 'package:git_touch/core/mvvm/mvvm.dart';

/// ViewModel for tabbed screens whose tab payloads are fetched
/// lazily and cached per tab.
///
/// This is the logic that used to live inside
/// `TabStatefulScaffold`'s `State` (`_payload0/1/2`, `_activeTab`,
/// `_loading`, `_error`, `_refresh` and the tab-switch handler).
/// Unlike the old scaffold it supports any number of tabs instead
/// of three hard-coded payload fields.
abstract class TabViewModel<T> extends BaseViewModel {
  final int tabCount;

  final List<T?> _payloads;

  TabViewModel(this.tabCount) : _payloads = List<T?>.filled(tabCount, null);

  T? payloadFor(int index) => _payloads[index];

  T? get payload => _payloads[_activeTab];

  int _activeTab = 0;
  int get activeTab => _activeTab;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  set isLoading(bool value) {
    setProperty(value, _isLoading, (v) => _isLoading = v);
  }

  bool _initialized = false;

  late final AsyncRelayCommand refreshCommand = AsyncRelayCommand(
    _refresh,
    onError: (err) => errorMessage = err.toString(),
  );

  late final AsyncRelayCommandWithParam<int> selectTabCommand =
      AsyncRelayCommandWithParam<int>(
    _selectTab,
    onError: (err) => errorMessage = err.toString(),
  );

  /// Repository/service call for one tab. Override in every concrete
  /// ViewModel: this body is the code that used to be the
  /// `fetchData:` closure in the screen file.
  Future<T> fetchTab(int activeTab);

  /// First-load entry point called once by the owning View's
  /// `initState`. Subsequent calls are no-ops.
  Future<void> initialize() {
    if (_initialized) return Future<void>.value();
    _initialized = true;
    return refreshCommand.execute();
  }

  /// Switches the active tab, fetching (and caching) its payload on
  /// first visit — same semantics as the old scaffold's
  /// `onTabSwitch`.
  Future<void> selectTab(int index) => _selectTab(index);

  Future<void> _selectTab(int index) async {
    if (_isLoading) return;
    _activeTab = index;
    notifyListeners();
    if (_payloads[index] == null) {
      await _refresh();
    }
  }

  Future<void> _refresh() async {
    errorMessage = '';
    isLoading = true;
    isBusy = true;
    try {
      _payloads[_activeTab] = await fetchTab(_activeTab);
      notifyListeners();
    } finally {
      isLoading = false;
      isBusy = false;
    }
  }
}
