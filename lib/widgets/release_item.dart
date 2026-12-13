
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/widgets/avatar.dart';
import 'package:git_touch/widgets/markdown_view.dart';
import 'package:git_touch/widgets/table_view.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

class ReleaseItem extends StatelessWidget {
  final String? login;
  final DateTime? publishedAt;
  final String? name;
  final String? avatarUrl;
  final String? tagName;
  final String? description;
  final List<GhReleaseAsset>? releaseAssets;

  ReleaseItem(
      {required this.login,
      required this.publishedAt,
      required this.name,
      required this.tagName,
      required this.avatarUrl,
      required this.description,
      this.releaseAssets});

  ReleaseItem.rest(GhReleaseItem v)
      : login = v.author?.login,
        publishedAt = v.publishedAt,
        name = v.name ?? v.tagName,
        avatarUrl = v.author?.avatarUrl,
        tagName = v.tagName,
        description = v.body,
        releaseAssets = v.assets;

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeModel>(context);
    return Column(
      children: [
        SizedBox(
          height: 12,
        ),
        Row(children: <Widget>[
          Avatar(url: avatarUrl, size: AvatarSize.large),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      name ?? tagName ?? '',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                DefaultTextStyle(
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  child: Text(
                      login! + " released " + timeago.format(publishedAt!)),
                ),
              ],
            ),
          ),
        ]),
        if (description != null && description!.isNotEmpty) ...[
          MarkdownFlutterView(
            description,
          ),
          SizedBox(height: 10),
        ],
        Card(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          margin: EdgeInsets.all(0),
          child: ExpansionTile(
            title: Text(
              'Assets (' + (releaseAssets?.length ?? 0).toString() + ')',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600),
            ),
            children: <Widget>[
              TableView(
                hasIcon: false,
                items: [
                  if (releaseAssets != null)
                    for (var asset in releaseAssets!)
                      TableViewItem(
                        text: Text(
                          asset.name,
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w400),
                        ),
                        rightWidget: IconButton(
                            onPressed: () {
                              theme.push(context, asset.downloadUrl);
                            },
                            icon: Icon(Ionicons.download_outline)),
                        hideRightChevron: true,
                      ),
                ],
              )
            ],
          ),
        )
      ],
    );
  }
}
