import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gl_members_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/user_item.dart';
import 'package:provider/provider.dart';

/// View for the members list. Fetching lives in
/// [GlMembersViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GlMembersScreen extends StatefulWidget {
  final int id;
  final String type;
  GlMembersScreen(this.id, this.type);

  // https://docs.gitlab.com/ee/api/access_requests.html#valid-access-levels
  static const accessLevelMap = {
    10: 'Guest',
    20: 'Reporter',
    30: 'Developer',
    40: 'Maintainer',
    50: 'Owner',
  };

  @override
  _GlMembersScreenState createState() => _GlMembersScreenState();
}

class _GlMembersScreenState extends State<GlMembersScreen> {
  late final GlMembersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlMembersViewModel(
      context.read<AuthModel>(),
      widget.id,
      widget.type,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListScaffold(
      title: AppBarTitle('Members'),
      viewModel: _viewModel,
      itemBuilder: (v) {
        return UserItem.gitlab(
          avatarUrl: v.avatarUrl,
          login: v.username,
          name: v.name,
          bio: Text(GlMembersScreen.accessLevelMap[v.accessLevel!] ?? ''),
          id: v.id,
        );
      },
    );
  }
}
