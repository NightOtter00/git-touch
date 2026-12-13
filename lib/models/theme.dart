import 'package:universal_io/io.dart';
import 'package:fimber/fimber.dart';
import 'package:fluro/fluro.dart';
import 'package:git_touch/core/mvvm/observable_object.dart';

import 'package:material_ui/material_ui.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/widgets/action_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

class AppBrightnessType {
  static const followSystem = 0;
  static const light = 1;
  static const dark = 2;
  static const values = [
    AppBrightnessType.followSystem,
    AppBrightnessType.light,
    AppBrightnessType.dark
  ];
}

class AppMarkdownType {
  static const flutter = 0;
  static const webview = 1;
  static const values = [AppMarkdownType.flutter, AppMarkdownType.webview];
}

class PickerItem<T> {
  final T value;
  final String? text;
  PickerItem(this.value, {required this.text});
}

class PickerGroupItem<T> {
  final T value;
  final List<PickerItem<T>> items;
  final Function(T value)? onChange;
  final Function(T value)? onClose;

  PickerGroupItem({
    required this.value,
    required this.items,
    this.onChange,
    this.onClose,
  });
}

// No animation. For replacing route
// TODO: Go back
class StaticRoute extends PageRouteBuilder {
  final WidgetBuilder? builder;
  StaticRoute({this.builder})
      : super(
          pageBuilder: (BuildContext context, Animation<double> animation,
              Animation<double> secondaryAnimation) {
            return builder!(context);
          },
          transitionsBuilder: (BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
              Widget child) {
            return child;
          },
        );
}

/// App-level state (brightness mode, markdown engine, router) and
/// the Material 3 dialog/sheet helpers. There is no custom theme
/// or palette anymore: colors/typography come from the
/// `ColorScheme`/`TextTheme` built in `app.dart`
/// (`ColorScheme.fromSeed`, `Typography.material2021`), read by
/// widgets through `Theme.of(context)`.
class ThemeModel extends ObservableObject {
  String? markdownCss;

  Brightness systemBrightness = Brightness.light;
  void setSystemBrightness(Brightness v) {
    if (v != systemBrightness) {
      Future.microtask(() {
        systemBrightness = v;
        notifyListeners();
      });
    }
  }

  int? _brightnessValue = AppBrightnessType.followSystem;
  int? get brighnessValue => _brightnessValue;

  // could be null
  Brightness get brightness {
    switch (_brightnessValue) {
      case AppBrightnessType.light:
        return Brightness.light;
      case AppBrightnessType.dark:
        return Brightness.dark;
      default:
        return systemBrightness;
    }
  }

  Future<void> setBrightness(int v) async {
    _brightnessValue = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(StorageKeys.iBrightness, v);
    Fimber.d('write brightness: $v');
    notifyListeners();
  }

  // markdown render engine
  int? _markdown;
  int? get markdown => _markdown;
  Future<void> setMarkdown(int v) async {
    _markdown = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(StorageKeys.iMarkdown, v);
    Fimber.d('write markdown engine: $v');
    notifyListeners();
  }

  bool get shouldUseMarkdownFlutterView {
    // webview on macOS not working
    if (Platform.isMacOS) return true;

    // webview_flutter has no Windows/Linux platform implementation
    if (Platform.isWindows || Platform.isLinux) return true;

    // android webview has some issues, prefer flutter
    // https://github.com/git-touch/git-touch/issues/132
    if (Platform.isAndroid && markdown == null) return true;

    // otherwise, prefer webview
    return markdown == AppMarkdownType.flutter;
  }

  // Localization was removed from the app: no locale state.

  final router = FluroRouter();

  Future<void> init() async {
    // Optional asset: the build intentionally bundles no assets
    // (see pubspec), so a missing CSS file must not fail startup.
    // MarkdownWebView then renders plain unstyled HTML.
    try {
      markdownCss = await rootBundle.loadString('images/github-markdown.css');
    } catch (_) {
      markdownCss = '';
    }

    final prefs = await SharedPreferences.getInstance();

    final b = prefs.getInt(StorageKeys.iBrightness);
    Fimber.d('read brightness: $b');
    if (AppBrightnessType.values.contains(b)) {
      _brightnessValue = b;
    }
    final m = prefs.getInt(StorageKeys.iMarkdown);
    if (AppMarkdownType.values.contains(m)) {
      _markdown = m;
    }
    notifyListeners();
  }

  push(BuildContext context, String url, {bool replace = false}) {
    // Fimber.d(url);
    if (url.startsWith('/')) {
      return router.navigateTo(
        context,
        url,
        transition: TransitionType.material,
        replace: replace,
      );
    } else {
      launchUrl(url);
    }
  }

  /// M3 alert dialog (replaces the old compat `MaterialAlertDialog`).
  Future<void> showWarning(BuildContext context, String message) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(context, true);
              },
            ),
          ],
        );
      },
    );
  }

  /// M3 confirm dialog: Cancel / OK text buttons.
  Future<bool?> showConfirm(BuildContext context, Widget content) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: content,
          actions: <Widget>[
            TextButton(
              child: const Text('cancel'),
              onPressed: () {
                Navigator.pop(context, false);
              },
            ),
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(context, true);
              },
            ),
          ],
        );
      },
    );
  }

  /// M3 picker: modal bottom sheet with a radio list (M3 has no
  /// wheel picker; this replaces the old Cupertino-style
  /// `MaterialPicker`). Tapping an item fires [PickerGroupItem.onChange]
  /// immediately (live preview, as before); Confirm fires `onClose`
  /// with the selection.
  showPicker(BuildContext context, PickerGroupItem<String?> groupItem) async {
    String? selected = groupItem.value;
    final confirmed = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      TextButton(
                        child: Text('Cancel'),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      TextButton(
                        child: Text('Confirm'),
                        onPressed: () {
                          Navigator.pop(context, selected);
                        },
                      ),
                    ],
                  ),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (var item in groupItem.items)
                          ListTile(
                            title: Text(item.text ?? ''),
                            selected: selected == item.value,
                            trailing: selected == item.value
                                ? Icon(
                                    Icons.check,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  )
                                : null,
                            onTap: () {
                              setSheetState(() {
                                selected = item.value;
                              });
                              if (groupItem.onChange != null) {
                                groupItem.onChange!(item.value);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (confirmed != null) {
      groupItem.onClose?.call(confirmed);
    }
  }

  /// M3 bottom-sheet action list (replaces the compat
  /// `MaterialActionSheet`): `ListTile` rows, destructive items in
  /// the scheme error color.
  showActions(BuildContext context, List<ActionItem> actionItems) async {
    final value = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (BuildContext context) {
        final scheme = Theme.of(context).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Text(
                  'Actions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (var entry in actionItems.asMap().entries)
                ListTile(
                  leading: entry.value.iconData == null
                      ? null
                      : Icon(entry.value.iconData),
                  title: Text(
                    entry.value.text!,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: entry.value.isDestructiveAction
                          ? scheme.error
                          : scheme.onSurface,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context, entry.key);
                  },
                ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Cancel'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );

    if (!context.mounted) return;
    if (value != null) {
      actionItems[value].onTap!(context);
    }
  }
}
