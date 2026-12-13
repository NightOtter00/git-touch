import 'dart:async';

import 'package:flutter/foundation.dart';

/// Flutter equivalent of CommunityToolkit.Mvvm's `RelayCommand`
/// (generated from a `[RelayCommand]` method in MAUI).
///
/// The View calls [execute] from `onTap`/`onPressed`/`onRefresh`
/// instead of putting business logic in callbacks:
///
/// ```dart
/// ElevatedButton(onPressed: vm.saveCommand.execute, child: Text('Save'))
/// ```
class RelayCommand with ChangeNotifier {
  final VoidCallback _execute;
  final bool Function()? _canExecute;

  RelayCommand(this._execute, {bool Function()? canExecute})
      : _canExecute = canExecute;

  bool canExecute() => _canExecute?.call() ?? true;

  void execute() {
    if (canExecute()) _execute();
  }

  /// Equivalent of `NotifyCanExecuteChanged()` in MAUI.
  void notifyCanExecuteChanged() => notifyListeners();
}

/// Equivalent of `AsyncRelayCommand` (a `[RelayCommand]` on an
/// `async Task` method in MAUI).
///
/// While the action runs [isRunning] is observable and [canExecute]
/// returns `false`, so a pull-to-refresh / submit button cannot be
/// triggered twice. Errors go to [onError] when provided (the owning
/// ViewModel normally turns them into its `errorMessage` property);
/// without an [onError] handler the error is rethrown, matching
/// `AsyncRelayCommand`'s default exception behaviour.
class AsyncRelayCommand with ChangeNotifier {
  final Future<void> Function() _action;
  final bool Function()? _canExecute;
  final void Function(Object error)? onError;

  bool _isRunning = false;
  bool get isRunning => _isRunning;

  AsyncRelayCommand(
    this._action, {
    bool Function()? canExecute,
    this.onError,
  }) : _canExecute = canExecute;

  bool canExecute() => !_isRunning && (_canExecute?.call() ?? true);

  Future<void> execute() async {
    if (!canExecute()) return;
    _isRunning = true;
    notifyListeners();
    try {
      await _action();
    } catch (err) {
      final handler = onError;
      if (handler != null) {
        handler(err);
      } else {
        rethrow;
      }
    } finally {
      _isRunning = false;
      notifyListeners();
    }
  }

  /// Equivalent of `NotifyCanExecuteChanged()` in MAUI.
  void notifyCanExecuteChanged() => notifyListeners();
}

/// `RelayCommand<T>` equivalent for commands taking a parameter,
/// e.g. selecting a tab or an account by index.
class RelayCommandWithParam<T> with ChangeNotifier {
  final void Function(T param) _execute;
  final bool Function(T param)? _canExecute;

  RelayCommandWithParam(this._execute, {bool Function(T param)? canExecute})
      : _canExecute = canExecute;

  bool canExecute(T param) => _canExecute?.call(param) ?? true;

  void execute(T param) {
    if (canExecute(param)) _execute(param);
  }

  void notifyCanExecuteChanged() => notifyListeners();
}

/// `AsyncRelayCommand<T>` equivalent; see [AsyncRelayCommand].
class AsyncRelayCommandWithParam<T> with ChangeNotifier {
  final Future<void> Function(T param) _action;
  final bool Function(T param)? _canExecute;
  final void Function(Object error)? onError;

  bool _isRunning = false;
  bool get isRunning => _isRunning;

  AsyncRelayCommandWithParam(
    this._action, {
    bool Function(T param)? canExecute,
    this.onError,
  }) : _canExecute = canExecute;

  bool canExecute(T param) =>
      !_isRunning && (_canExecute?.call(param) ?? true);

  Future<void> execute(T param) async {
    if (!canExecute(param)) return;
    _isRunning = true;
    notifyListeners();
    try {
      await _action(param);
    } catch (err) {
      final handler = onError;
      if (handler != null) {
        handler(err);
      } else {
        rethrow;
      }
    } finally {
      _isRunning = false;
      notifyListeners();
    }
  }

  void notifyCanExecuteChanged() => notifyListeners();
}
