import 'package:material_ui/material_ui.dart';

import 'package:git_touch/app.dart';
import 'package:git_touch/core/di/service_collection.dart';
import 'package:flutter/services.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

// The default `flutter create` widget test imports main.dart and
// expects MyApp to live there (it was moved to app.dart in the
// MVVM restructure).
export 'package:git_touch/app.dart' show MyApp;

void main() async {
  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://006354525fa244289c48169790fa3757@o71119.ingest.sentry.io/5814819';
    },
    // Init your App.
    appRunner: () async {
      // MAUI equivalent: `MauiProgram.CreateBuilder()` +
      // `builder.Services.AddSingleton<...>()` + `builder.Build()`.
      // `AppServices` constructs the singleton services, loads their
      // persisted state and registers every route (View) on the
      // navigation service.
      final services = await AppServices.createAsync();
      services.registerRoutes();

      // To match status bar color to app bar color
      SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
      ));

      runApp(services.wrapWithProviders(MyApp()));
    },
  );
}
