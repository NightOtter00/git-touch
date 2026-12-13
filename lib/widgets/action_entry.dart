
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/theme.dart';
import 'package:provider/provider.dart';

class ActionEntry extends StatelessWidget {
  final IconData? iconData;
  final String? url;
  final VoidCallback? onTap;
  ActionEntry({this.url, this.iconData, this.onTap});

  @override
  Widget build(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context);
    return IconButton(
      icon: Icon(iconData),
      onPressed: () {
        if (onTap != null) onTap!();
        if (url != null) themeModel.push(context, url!);
      },
    );
  }
}
