import 'package:fluro/fluro.dart';
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/code.dart';
import 'package:git_touch/models/notification.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/router.dart';
import 'package:git_touch/screens/not_found.dart';
import 'package:provider/provider.dart';

/// Dependency-injection composition root — the Flutter equivalent of
/// a MAUI `MauiProgram`:
///
/// ```csharp
/// var builder = MauiApp.CreateBuilder();
/// builder.Services.AddSingleton<AuthService>();
/// builder.Services.AddTransient<NewsPage>();
/// builder.Services.AddTransient<NewsViewModel>();
/// ```
///
/// Singleton app services (`AuthModel`, `ThemeModel`, `CodeModel`,
/// `NotificationModel` — each an `ObservableObject`) are created and
/// initialised once here and exposed through [providers], which
/// `main()` hands to `MultiProvider`. Page ViewModels are transient:
/// each screen (View) creates its own in `initState` from the
/// singleton services, exactly like a MAUI Page resolving a
/// transient ViewModel from `IServiceProvider` in its constructor.
class AppServices {
  final NotificationModel notificationModel;
  final ThemeModel themeModel;
  final AuthModel authModel;
  final CodeModel codeModel;

  AppServices._(
    this.notificationModel,
    this.themeModel,
    this.authModel,
    this.codeModel,
  );

  /// `AddSingleton<...>()` x4, then `await service.InitAsync()`:
  /// constructs every singleton and loads its persisted state.
  static Future<AppServices> createAsync() async {
    final notificationModel = NotificationModel();
    final themeModel = ThemeModel();
    final authModel = AuthModel();
    final codeModel = CodeModel();
    await Future.wait([
      themeModel.init(),
      authModel.init(),
      codeModel.init(),
    ]);
    return AppServices._(
      notificationModel,
      themeModel,
      authModel,
      codeModel,
    );
  }

  /// The `IServiceCollection` handed to the widget tree: wraps
  /// [child] in the singleton providers. (No explicit
  /// List<SingleChildWidget> return type anymore: that class is
  /// no longer exported by flutter/widgets.dart or material_ui
  /// in Flutter 3.50, so the MultiProvider graph is built here
  /// where the parameter type is inferred from provider itself.)
  Widget wrapWithProviders(Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => notificationModel),
        ChangeNotifierProvider(create: (_) => themeModel),
        ChangeNotifierProvider(create: (_) => authModel),
        ChangeNotifierProvider(create: (_) => codeModel),
      ],
      child: child,
    );
  }

  /// Page registrations: binds every route of the app to its View on
  /// the singleton navigation service's router. (Previously inlined
  /// in `main()`; registration order — common, GitLab,
  /// GitHub — is preserved.)
  void registerRoutes() {
    void register(List<RouterScreen> routes, String prefix) {
      for (final screen in routes) {
        themeModel.router.define(
          prefix + screen.path,
          handler: Handler(handlerFunc: screen.handler),
        );
      }
    }

    register(CommonRouter.routes, CommonRouter.prefix);
    register(GitlabRouter.routes, GitlabRouter.prefix);
    register(GithubRouter.routes, GithubRouter.prefix);

    // Bugfix: NotFoundScreen existed but was not reachable from
    // anywhere (no route, no fallback handler).
    themeModel.router.notFoundHandler = Handler(
      handlerFunc: (context, parameters) => NotFoundScreen(),
    );
  }
}
