import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/theme.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/widgets/border_view.dart';
import 'package:provider/provider.dart';

class TableViewHeader extends StatelessWidget {
  final String? title;

  TableViewHeader(this.title);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        title!.toUpperCase(),
        style: textTheme.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class TableViewItem extends StatelessWidget {
  final Widget text;
  final IconData? leftIconData;
  final Widget? leftWidget;
  final Widget? rightWidget;
  final void Function()? onTap;
  final String? url;
  final bool hideRightChevron;

  TableViewItem({
    required this.text,
    this.leftIconData,
    this.leftWidget,
    this.rightWidget,
    this.onTap,
    this.url,
    this.hideRightChevron = false,
  }) : assert(leftIconData == null || leftWidget == null);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final themeModel = Provider.of<ThemeModel>(context);
    final tappable = onTap != null || url != null;

    // M3 list row: ListTile with primary-tinted leading icon,
    // titleMedium text, variant-colored trailing value and the
    // standard M3 chevron.
    return ListTile(
      leading: leftWidget ??
          (leftIconData == null
              ? null
              : Icon(leftIconData, color: scheme.primary, size: 20)),
      title: DefaultTextStyle(
        style: textTheme.titleMedium!.copyWith(color: scheme.onSurface),
        overflow: TextOverflow.ellipsis,
        child: text,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (rightWidget != null)
            DefaultTextStyle(
              style: textTheme.bodyLarge!
                  .copyWith(color: scheme.onSurfaceVariant),
              child: rightWidget!,
            ),
          if (tappable && !hideRightChevron) ...[
            SizedBox(width: 6),
            Icon(Icons.chevron_right,
                size: 20, color: scheme.onSurfaceVariant),
          ],
        ],
      ),
      onTap: tappable
          ? () {
              if (onTap != null) onTap!();
              if (url != null) themeModel.push(context, url!);
            }
          : null,
    );
  }
}

class TableView extends StatelessWidget {
  final String? headerText;
  final Iterable<Widget> items;
  final bool? hasIcon;

  TableView({this.headerText, required this.items, this.hasIcon = true});

  double get _leftPadding => hasIcon == true ? 44 : 12;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // M3 grouped section: label + filled Card with dividers.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (headerText != null) TableViewHeader(headerText),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            elevation: 0,
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: join(
                BorderView(leftPadding: _leftPadding),
                items.toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
