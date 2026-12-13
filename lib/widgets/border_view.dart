import 'package:material_ui/material_ui.dart';

/// M3 divider (`outlineVariant` hairline) with an optional indent.
class BorderView extends StatelessWidget {
  final double? height;
  final double leftPadding;

  BorderView({
    this.height,
    this.leftPadding = 0,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (height == null) {
      return Divider(
        height: 1,
        thickness: 1,
        indent: leftPadding,
        color: scheme.outlineVariant,
      );
    }

    return Row(
      children: <Widget>[
        SizedBox(width: leftPadding, height: height),
        Expanded(
          child: SizedBox(
            height: height,
            child: DecoratedBox(
              decoration: BoxDecoration(color: scheme.outlineVariant),
            ),
          ),
        ),
      ],
    );
  }
}
