import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gl_starrers_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/user_item.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

/// View for the starrers list. Fetching lives in
/// [GlStarrersViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GlStarrersScreen extends StatefulWidget {
  final int id;
  GlStarrersScreen(this.id);

  @override
  _GlStarrersScreenState createState() => _GlStarrersScreenState();
}

class _GlStarrersScreenState extends State<GlStarrersScreen> {
  late final GlStarrersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlStarrersViewModel(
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
    return ListScaffold(
      title: AppBarTitle('Members'),
      viewModel: _viewModel,
      itemBuilder: (v) {
        return UserItem.gitlab(
          avatarUrl: v.user!.avatarUrl,
          login: v.user!.username,
          name: v.user!.name,
          bio: Text('Starred ' + timeago.format(v.starredSince!)),
          id: v.user!.id,
        );
      },
    );
  }
}
