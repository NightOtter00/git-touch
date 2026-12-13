import 'package:flutter/foundation.dart';

/// Flutter equivalent of CommunityToolkit.Mvvm's `ObservableObject`
/// (the base class of every MAUI ViewModel using `[ObservableProperty]`).
///
/// In MAUI `partial class …` with `[ObservableProperty] private …`
/// generates a setter that calls `SetProperty` (equality check +
/// `PropertyChanged`). In Dart there is no source generator, so the
/// setter calls [setProperty] explicitly:
///
/// ```dart
/// bool _isBusy = false;
/// bool get isBusy => _isBusy;
/// set isBusy(bool value) {
///   setProperty(value, _isBusy, (v) => _isBusy = v);
/// }
/// ```
abstract class ObservableObject with ChangeNotifier {
  /// Assignment helper mirroring `ObservableObject.SetProperty`:
  /// assigns and notifies only when the value actually changed.
  /// Returns `true` when a change was applied.
  bool setProperty<T>(
    T newValue,
    T currentValue,
    void Function(T value) assign,
  ) {
    if (newValue == currentValue) return false;
    assign(newValue);
    notifyListeners();
    return true;
  }
}
