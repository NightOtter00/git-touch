import 'package:git_touch/core/mvvm/mvvm.dart';
import 'package:git_touch/models/code.dart';

/// ViewModel for `CodeThemeScreen`.
///
/// Delegates the code-theme properties to [CodeModel] and forwards
/// its notifications so the View's `AnimatedBuilder` rebuilds (rows
/// and both `HighlightView` previews) on every change. (Bugfix: a
/// `ThemeModel` used to be injected here too but never read —
/// removed.) `showPicker` stays in the View (it needs a context);
/// its `onChange` calls the setters below.
class CodeThemeViewModel extends BaseViewModel {
  final CodeModel code;

  CodeThemeViewModel(this.code) {
    code.addListener(_forward);
  }

  void _forward() {
    notifyListeners();
  }

  @override
  void dispose() {
    code.removeListener(_forward);
    super.dispose();
  }

  int get fontSize => code.fontSize;
  String get fontFamily => code.fontFamily;
  String get theme => code.theme;
  String get themeDark => code.themeDark;
  String get fontFamilyUsed => code.fontFamilyUsed;

  Future<void> setFontSize(int v) async {
    await code.setFontSize(v);
  }

  Future<void> setFontFamily(String v) async {
    await code.setFontFamily(v);
  }

  Future<void> setTheme(String v) async {
    await code.setTheme(v);
  }

  Future<void> setThemeDark(String v) async {
    await code.setThemeDark(v);
  }
}
