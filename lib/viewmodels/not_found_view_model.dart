import 'package:git_touch/core/mvvm/mvvm.dart';

/// ViewModel for `NotFoundScreen`.
///
/// The screen is a pure presentation (a title and a body text, both
/// localised in the View, which is the only place with a usable
/// `BuildContext` for `AppLocalizations.of(context)`): it performs
/// no fetch and owns no mutable state. This ViewModel is therefore
/// intentionally minimal — it exists so the screen follows the same
/// lifecycle as every other migrated screen (created in `initState`,
/// disposed with the State, bound via `AnimatedBuilder`), and as the
/// place to grow if the not-found route ever carries the unmatched
/// URL or a recovery action.
class NotFoundViewModel extends BaseViewModel {
  bool _isNotFound = true;
  bool get isNotFound => _isNotFound;
  set isNotFound(bool value) {
    setProperty(value, _isNotFound, (v) => _isNotFound = v);
  }
}
