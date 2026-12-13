
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:github/github.dart' as github;

class LanguageBarItem {
  String? name;
  String? hexColor;
  double? ratio;
  LanguageBarItem({
    required this.name,
    required this.ratio,
    String? hexColor,
  }) : hexColor = hexColor ?? github.languageColors[name!];
}

class LanguageBar extends StatelessWidget {
  final List<LanguageBarItem> items;
  LanguageBar(this.items);

  @override
  Widget build(BuildContext context) {
    final langWidth = MediaQuery.of(context).size.width -
        CommonStyle.padding.left -
        CommonStyle.padding.right -
        items.length +
        1;

    return TextButton(
      style: TextButton.styleFrom(
        minimumSize: Size(0, 0),
        padding: EdgeInsets.zero,
      ),
      onPressed: () {
        showModalBottomSheet(
          context: context,
          useSafeArea: true,
          builder: _buildPopup,
        );
      },
      child: Container(
        padding: CommonStyle.padding.copyWith(top: 8, bottom: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: SizedBox(
            height: 10,
            child: Row(
              children: join(
                SizedBox(width: 1),
                items
                    .map((lang) => Container(
                        color: convertColor(lang.hexColor),
                        width: langWidth * lang.ratio!))
                    .toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPopup(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final edge in items)
            ListTile(
              leading: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: convertColor(edge.hexColor),
                  shape: BoxShape.circle,
                ),
              ),
              title: Text(
                edge.name!,
                style: textTheme.bodyLarge
                    ?.copyWith(color: scheme.onSurface),
              ),
              trailing: Text(
                '${(edge.ratio! * 100).toStringAsFixed(1)}%',
                style: textTheme.bodyLarge
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}
