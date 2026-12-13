import 'package:git_touch/core/mvvm/mvvm.dart';

/// Payload of a [LongListViewModel]: header data plus the leading
/// and trailing items of a potentially very long list (issue/PR
/// timelines). Moved here from `scaffolds/long_list.dart` so the
/// ViewModel does not depend on a widget file.
class LongListPayload<T, K> {
  T header;
  int totalCount;
  String? cursor;
  List<K> leadingItems;
  List<K>? trailingItems;

  LongListPayload({
    required this.header,
    required this.totalCount,
    required this.cursor,
    required this.leadingItems,
    this.trailingItems,
  });
}

/// ViewModel for the long-list screens (issue/pull-request detail).
///
/// This is the logic that used to live inside
/// `LongListStatefulScaffold`'s `State` (`_refresh`, `_loadMore`,
/// `payload`, `loading`/`loadingMore`/`error`). It loads the first
/// and last items up front and reveals the hidden middle on demand
/// via [loadMoreCommand].
abstract class LongListViewModel<T, K> extends BaseViewModel {
  LongListPayload<T, K>? _payload;
  LongListPayload<T, K>? get payload => _payload;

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
    canExecute: () => !_isLoadingMore && _payload != null,
    onError: (err) => errorMessage = err.toString(),
  );

  /// Initial load (leading + trailing items). Override in concrete
  /// ViewModels: this body is the code that used to be the
  /// `onRefresh:` closure in the screen file.
  Future<LongListPayload<T, K>> fetchRefresh();

  /// Reveals more hidden items from [cursor]. Override in concrete
  /// ViewModels: this body is the code that used to be the
  /// `onLoadMore:` closure in the screen file.
  Future<LongListPayload<T, K>> fetchLoadMore(String? cursor);

  /// First-load entry point called once by the owning View's
  /// `initState`. Subsequent calls are no-ops.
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
      _payload = await fetchRefresh();
      notifyListeners();
    } finally {
      isLoading = false;
      isBusy = false;
    }
  }

  Future<void> _loadMore() async {
    isLoadingMore = true;
    isBusy = true;
    try {
      final newPayload = await fetchLoadMore(_payload!.cursor);
      _payload!.totalCount = newPayload.totalCount;
      _payload!.cursor = newPayload.cursor;
      _payload!.leadingItems.addAll(newPayload.leadingItems);
      notifyListeners();
    } finally {
      isLoadingMore = false;
      isBusy = false;
    }
  }
}
