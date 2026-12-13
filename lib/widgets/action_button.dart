import 'package:material_ui/material_ui.dart';

import 'package:git_touch/utils/utils.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/models/theme.dart';
import 'package:share_plus/share_plus.dart';

class ActionItem {
  String? text;
  String? url;
  bool isDestructiveAction;
  void Function(BuildContext context)? onTap;
  IconData? iconData;

  ActionItem({
    required this.text,
    this.onTap,
    this.url,
    this.iconData,
    this.isDestructiveAction = false,
  });

  static List<ActionItem> getUrlActions(String? url) {
    return [
      ActionItem(
        text: 'Share',
        iconData: Octicons.rocket,
        onTap: (_) {
          SharePlus.instance.share(ShareParams(text: url!));
        },
      ),
      ActionItem(
        text: 'Open in Browser',
        iconData: Octicons.globe,
        onTap: (_) {
          launchUrl(url);
        },
      ),
    ];
  }
}

class ActionButton extends StatelessWidget {
  final String title;
  final List<ActionItem> items;
  final IconData iconData;
  final int? selected;

  ActionButton({
    required this.title,
    required this.items,
    this.iconData = Ionicons.ellipsis_horizontal,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context);
    return IconButton(
      icon: Icon(iconData),
      onPressed: () async {
        // M3 modal bottom sheet with ListTile rows.
        var value = await showModalBottomSheet<int>(
          context: context,
          useSafeArea: true,
          builder: (BuildContext context) {
            final scheme = Theme.of(context).colorScheme;
            final textTheme = Theme.of(context).textTheme;
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Text(title, style: textTheme.titleMedium),
                  ),
                  for (var entry in items.asMap().entries)
                    ListTile(
                      leading: entry.value.iconData == null
                          ? null
                          : Icon(entry.value.iconData),
                      title: Text(
                        entry.value.text!,
                        style: textTheme.bodyLarge?.copyWith(
                          color: entry.value.isDestructiveAction
                              ? scheme.error
                              : scheme.onSurface,
                          fontWeight: selected == entry.key
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                      ),
                      trailing: selected == entry.key
                          ? Icon(Icons.check, color: scheme.primary)
                          : null,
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

        if (value != null && context.mounted) {
          if (items[value].onTap != null) items[value].onTap!(context);
          if (items[value].url != null)
            themeModel.push(context, items[value].url!);
        }
      },
    );
  }
}
