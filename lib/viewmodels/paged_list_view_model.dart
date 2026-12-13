import 'package:git_touch/core/mvvm/mvvm.dart';
import 'package:git_touch/utils/utils.dart';

/// ViewModel for infinite-scroll list screens.
///
/// This is the logic that used to live inside
/// `ListStatefulScaffold`'s `State` (the `fetch` delegate, the
/// `items`/`cursor`/`hasMore`/`loading` fields and the
/// `_refresh`/`_loadMore` methods). In MAUI terms:
///
/// * [fetchPage]       ~= the repository call inside a `[RelayCommand]`
/// * [refreshCommand]  ~= `[RelayCommand] async Task Refresh()`
/// * [loadMoreCommand] ~= `[RelayCommand] async Task LoadMore()`
/// * [initialize]      ~= the first `RefreshCommand.Execute(null)`
///   a Page issues from its constructor/`OnAppearing`
///
/// A concrete ViewModel only implements [fetchPage]; the View
/// (`ListScaffold`) binds to [items]/[isLoading]/[errorMessage] and
/// issues the commands. `K` is the cursor type (`int` page,
/// `String?` GraphQL end-cursor, ...), exactly as the old scaffold's
/// two type parameters.
abstract class PagedListViewModel<T, K> extends BaseViewModel {
  List<T> _items = <T>[];
  List<T> get items => _items;

  K? _cursor;
  K? get cursor => _cursor;

  bool? _hasMore;
  bool? get hasMore => _hasMore;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  set isLoading(bool value) {
    setProperty(value, _isLoading, (v) => _isLoading = v);
  }

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;
  set isLoadingMore(bool value) {
    setProperty(value, _isLoadingMore, (v) => _isLoadingMore = v);
  }

  bool _initialized = false;

  late final AsyncRelayCommand refreshCommand = AsyncRelayCommand(
    _refresh,
    onError: (err) => errorMessage = err.toString(),
  );

  late final AsyncRelayCommand loadMoreCommand = AsyncRelayCommand(
    _loadMore,
    canExecute: () =>
        !_isLoading && !_isLoadingMore && _hasMore != false,
    onError: (err) => errorMessage = err.toString(),
  );

  /// Repository/service call for one page. [cursor] is `null` for the
  /// first page (refresh) and the previous page's cursor afterwards.
  /// Override in every concrete list ViewModel: this body is the code
  /// that used to be the `fetch:` closure in the screen file.
  Future<ListPayload<T, K>> fetchPage(K? cursor);

  /// First-load entry point called once by the owning View's
  /// `initState` (the Page `BindingContext` assignment + appearing
  /// load in MAUI). Subsequent calls are no-ops.
  Future<void> initialize() {
    if (_initialized) return Future<void>.value();
    _initialized = true;
    return refreshCommand.execute();
  }

  Future<void> _refresh() async {
    errorMessage = '';
    isLoading = true;
    isBusy = true;
    try {
      final payload = await fetchPage(null);
      _items = payload.items.toList();
      _cursor = payload.cursor;
      _hasMore = payload.hasMore;
      notifyListeners();
    } finally {
      isLoading = false;
      isBusy = false;
    }
  }

  Future<void> _loadMore() async {
    if (_hasMore == false) return;
    isLoadingMore = true;
    isBusy = true;
    try {
      final payload = await fetchPage(_cursor);
      _items.addAll(payload.items);
      _cursor = payload.cursor;
      _hasMore = payload.hasMore;
      notifyListeners();
    } finally {
      isLoadingMore = false;
      isBusy = false;
    }
  }
}
