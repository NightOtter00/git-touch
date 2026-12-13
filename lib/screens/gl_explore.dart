import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gl_explore_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/repository_item.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

/// View for the project explore list. Fetching lives in
/// [GlExploreViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GlExploreScreen extends StatefulWidget {
  @override
  _GlExploreScreenState createState() => _GlExploreScreenState();
}

class _GlExploreScreenState extends State<GlExploreScreen> {
  late final GlExploreViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlExploreViewModel(context.read<AuthModel>());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListScaffold(
      title: AppBarTitle('Explore'),
      viewModel: _viewModel,
      itemBuilder: (v) {
        return RepositoryItem.gl(
          payload: v,
          note: 'Updated ${timeago.format(v.lastActivityAt!)}',
        );
      },
    );
  }
}
