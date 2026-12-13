import 'package:material_ui/material_ui.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/widgets/avatar.dart';
import 'package:git_touch/widgets/mutation_button.dart';

class UserHeader extends StatelessWidget {
  final String? avatarUrl;
  final String? name;
  final String? login;
  final DateTime? createdAt;
  final String? bio;
  final List<Widget> rightWidgets;

  UserHeader({
    required this.avatarUrl,
    required this.name,
    required this.login,
    required this.createdAt,
    required this.bio,
    bool isViewer = false,
    List<Widget>? rightWidgets,
  }) : rightWidgets = [
          if (isViewer)
            MutationButton(
              active: false,
              text: 'Switch accounts',
              url: '/login',
            )
          else
            ...(rightWidgets ?? []),
        ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: CommonStyle.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Avatar(url: avatarUrl, size: AvatarSize.extraLarge),
              if (rightWidgets.isNotEmpty) ...[
                Expanded(child: Container()),
                ...rightWidgets,
              ]
            ],
          ),
          SizedBox(height: 8),
          if (name != null && name!.isNotEmpty) ...[
            Text(
              name!,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 4),
          ],
          Text(
            login!,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.primary),
          ),
          SizedBox(height: 8),
          if (createdAt != null)
            Row(
              children: <Widget>[
                Icon(
                  Octicons.clock,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 4),
                Text(
                  'Joined on ${dateFormat.format(createdAt!)}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          if (bio != null && bio!.isNotEmpty) ...[
            SizedBox(height: 10),
            Text(
              bio!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            )
          ]
        ],
      ),
    );
  }
}
