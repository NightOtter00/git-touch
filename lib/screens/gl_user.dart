import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gl_user_view_model.dart';
import 'package:git_touch/widgets/action_entry.dart';
import 'package:git_touch/widgets/repository_item.dart';
import 'package:git_touch/widgets/table_view.dart';
import 'package:git_touch/widgets/user_header.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

/// View for a GitLab user. Fetching lives in [GlUserViewModel];
/// this widget only creates it (once, in `initState`) and binds
/// the payload.
class GlUserScreen extends StatefulWidget {
  final int? id;
  GlUserScreen(this.id);
  bool get isViewer => id == null;

  @override
  _GlUserScreenState createState() => _GlUserScreenState();
}

class _GlUserScreenState extends State<GlUserScreen> {
  late final GlUserViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlUserViewModel(
      context.read<AuthModel>(),
      widget.id,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isViewer = widget.isViewer;
    return RefreshScaffold(
      title: Text(isViewer
          ? 'Me'
          : 'User'),
      viewModel: _viewModel,
      action: isViewer
          ? ActionEntry(
              iconData: Ionicons.cog,
              url: '/settings',
            )
          : null,
      bodyBuilder: (data, _) {
        final user = data.item1;
        final projects = data.item2;

        return Column(
          children: <Widget>[
            UserHeader(
              login: user.username,
              avatarUrl: user.avatarUrl,
              name: user.name,
              createdAt: user.createdAt,
              bio: user.bio,
              isViewer: isViewer,
            ),
            CommonStyle.border,
            if (isViewer)
              TableView(items: [
                TableViewItem(
                  leftIconData: Ionicons.cog,
                  text: Text('Settings'),
                  url: '/settings',
                ),
                TableViewItem(
                  leftIconData: Ionicons.information_circle_outline,
                  text: Text('About'),
                  url: '/about',
                ),
              ]),
            Column(
              children: <Widget>[
                for (var v in projects)
                  RepositoryItem.gl(
                    payload: v,
                    note: 'Updated ${timeago.format(v.lastActivityAt!)}',
                  )
              ],
            )
          ],
        );
      },
    );
  }
}
