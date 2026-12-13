import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';
import 'package:git_touch/models/theme.dart';

/// Tappable wrapper: M3 ripple via `InkWell` (replaces the old
/// theme-switched TextButton/InkWell pair and the manual
/// press-highlight `MaterialLink`).
class LinkWidget extends StatelessWidget {
  final Widget child;
  final String? url;
  final Function? onTap;
  final Function? onLongPress;

  LinkWidget({
    required this.child,
    this.url,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context);
    return InkWell(
      child: child,
      onTap: () async {
        if (onTap != null) onTap!();
        if (url != null) themeModel.push(context, url!);
      },
      onLongPress: onLongPress as void Function()?,
    );
  }
}
