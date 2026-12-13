import 'package:material_ui/material_ui.dart';
import 'package:git_touch/home.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/theme.dart';
import 'package:provider/provider.dart';

/// Root widget. Localization was removed: the app now always uses
/// the built-in English strings (formerly `AppLocalizations`), so
/// there are no delegates, supported locales or locale resolution.
///
/// The whole app is Material 3 (official `material_ui` package):
/// `useMaterial3: true` with a `ColorScheme.fromSeed` scheme and
/// the M3 typography (`Typography.material2021` defaults applied
/// by `ThemeData` from the scheme). No custom palette, colors or
/// text styles are layered on top — widgets read colors/typography
/// from `Theme.of(context).colorScheme` / `.textTheme`.
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthModel>(context);
    final theme = Provider.of<ThemeModel>(context);

    // GitHub Primer blue 500 as the M3 seed color; fromSeed derives
    // the full light/dark tonal schemes (surfaces, containers,
    // outline variants...) that replace the old custom Palette.
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0969da),
      brightness: theme.brightness,
    );

    return Container(
      key: auth.rootKey,
      child: MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: scheme,
          textTheme: Typography.englishLike2021.apply(
                bodyColor: scheme.onSurface,
                displayColor: scheme.onSurface,
              ),
          // M3 filled text fields (surface-container fill, 12dp
          // rounded corners, no border) everywhere by default.
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: scheme.surfaceContainerHighest,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: scheme.primary, width: 2),
            ),
          ),
          pageTransitionsTheme: PageTransitionsTheme(
            builders: {
              TargetPlatform.android: ZoomPageTransitionsBuilder(),
            },
          ),
        ),
        home: Home(),
      ),
    );
  }
}
