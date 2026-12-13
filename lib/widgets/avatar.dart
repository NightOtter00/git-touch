import 'package:fimber/fimber.dart';
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/widgets/link.dart';
import 'package:provider/provider.dart';

class AvatarSize {
  static const double extraSmall = 20;
  static const double small = 24;
  static const double medium = 36;
  static const double large = 48;
  static const double extraLarge = 64;
}

class Avatar extends StatelessWidget {
  final String? url;
  final double size;
  final String? linkUrl;
  final BorderRadius? borderRadius;

  Avatar({
    required this.url,
    this.size = AvatarSize.medium,
    this.linkUrl,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    // Generic fallback (no bundled avatar assets by design).
    final fallbackWidget = Container(
      width: size,
      height: size,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.person_outline,
        size: size * 0.6,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );

    final widget = ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(size / 2),
      child: url == null
          ? fallbackWidget
          : Image.network(
              url!,
              width: size,
              height: size,
              errorBuilder: (_, __, ___) {
                Fimber.e('image error: ' + url!);
                return fallbackWidget;
              },
            ),
    );
    if (linkUrl == null) return widget;
    return LinkWidget(
      child: widget,
      onTap: () {
        context.read<ThemeModel>().push(context, linkUrl!);
      },
    );
  }
}
