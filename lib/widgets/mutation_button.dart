
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/theme.dart';
import 'package:provider/provider.dart';

/// M3 toggle-style button: filled when active, outlined when not.
class MutationButton extends StatelessWidget {
  final bool? active;
  final String text;
  final String? url;
  final VoidCallback? onTap;

  MutationButton({
    required this.active,
    required this.text,
    this.url,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context);
    void handleTap() {
      if (onTap != null) onTap!();
      if (url != null) themeModel.push(context, url!);
    }

    if (active!) {
      return FilledButton(onPressed: handleTap, child: Text(text));
    }
    return OutlinedButton(onPressed: handleTap, child: Text(text));
  }
}
