import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/viewmodels/gl_group_view_model.dart';
import 'package:git_touch/widgets/entry_item.dart';
import 'package:git_touch/widgets/repository_item.dart';
import 'package:git_touch/widgets/user_header.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:timeago/timeago.dart' as timeago;

/// View for a GitLab group. Fetching lives in
/// [GlGroupViewModel]; this widget only creates it (once, in
/// `initState`) and binds the payload.
class GlGroupScreen extends StatefulWidget {
  final int id;
  GlGroupScreen(this.id);

  @override
  _GlGroupScreenState createState() => _GlGroupScreenState();
}

class _GlGroupScreenState extends State<GlGroupScreen> {
  late final GlGroupViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlGroupViewModel(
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
    return RefreshScaffold(
      title: Text('Group'),
      viewModel: _viewModel,
      bodyBuilder: (data, _) {
        final p = data.item1;
        return Column(
          children: <Widget>[
            UserHeader(
              login: p.path,
              avatarUrl: p.avatarUrl,
              name: p.name,
              createdAt: null,
              bio: p.description,
            ),
            CommonStyle.border,
            Row(children: [
              EntryItem(
                count: data.item2,
                text: 'Members',
                url: '/gitlab/groups/${widget.id}/members',
              ),
            ]),
            CommonStyle.border,
            Column(
              children: <Widget>[
                for (var v in p.projects!)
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
