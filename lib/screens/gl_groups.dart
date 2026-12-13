import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gl_groups_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/user_item.dart';
import 'package:provider/provider.dart';

/// View for the groups list. Fetching lives in
/// [GlGroupsViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GlGroupsScreenn extends StatefulWidget {
  @override
  _GlGroupsScreennState createState() => _GlGroupsScreennState();
}

class _GlGroupsScreennState extends State<GlGroupsScreenn> {
  late final GlGroupsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlGroupsViewModel(context.read<AuthModel>());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListScaffold(
      title: AppBarTitle('Groups'),
      viewModel: _viewModel,
      itemBuilder: (v) {
        return UserItem.gitlabGroup(
          avatarUrl: v.avatarUrl,
          login: v.path,
          name: v.name,
          bio: Text(v.description ?? ''),
          id: v.id,
        );
      },
    );
  }
}
