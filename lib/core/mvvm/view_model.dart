import 'observable_object.dart';

/// Base class for every screen ViewModel, equivalent to the abstract
/// `ObservableObject`/base ViewModel commonly used in MAUI samples:
///
/// * [isBusy]       ~= `[ObservableProperty] bool _isBusy`
/// * [errorMessage] ~= `[ObservableProperty] string _errorMessage`
/// * [executeBusy]  ~= the `BusyIndicator`-style async wrapper used
///   around `[RelayCommand]`s in MAUI (`IsBusy = true; try {...}
///   catch { Error = ... } finally { IsBusy = false; }`)
///
/// Concrete ViewModels extend this (directly or via
/// `PagedListViewModel`/`RefreshViewModel`/...) and expose their own
/// observable properties and commands. Views bind to them with
/// `AnimatedBuilder`/`Consumer`, the Flutter equivalent of MAUI
/// `{Binding ...}` markup.
abstract class BaseViewModel extends ObservableObject {
  bool _isBusy = false;
  bool get isBusy => _isBusy;
  set isBusy(bool value) {
    setProperty(value, _isBusy, (v) => _isBusy = v);
  }

  String _errorMessage = '';
  String get errorMessage => _errorMessage;
  bool get hasError => _errorMessage.isNotEmpty;
  set errorMessage(String value) {
    setProperty(value, _errorMessage, (v) => _errorMessage = v);
  }

  /// Runs [action] as a busy operation: sets [isBusy], clears any
  /// previous [errorMessage], captures failures into [errorMessage]
  /// instead of throwing across the View boundary.
  Future<void> executeBusy(Future<void> Function() action) async {
    isBusy = true;
    errorMessage = '';
    try {
      await action();
    } catch (err) {
      errorMessage = err.toString();
    } finally {
      isBusy = false;
    }
  }
}
