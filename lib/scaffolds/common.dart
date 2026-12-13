
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/theme.dart';
import 'package:provider/provider.dart';

/// Material 3 scaffold: `Scaffold` + `AppBar` from `material_ui`
/// (the old Material/Cupertino theme switch is gone — M3 is the
/// only theme).
class CommonScaffold extends StatelessWidget {
  final Widget title;
  final Widget body;
  final Widget? action;
  final PreferredSizeWidget? bottom;

  CommonScaffold({
    required this.title,
    required this.body,
    this.action,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeModel>(context);
    // FIXME: A hack to get brightness before MaterialApp been built
    theme.setSystemBrightness(MediaQuery.of(context).platformBrightness);

    return Scaffold(
      appBar: AppBar(
        title: title,
        actions: [
          if (action != null) action!,
        ],
        bottom: bottom,
      ),
      body: body,
    );
  }
}
