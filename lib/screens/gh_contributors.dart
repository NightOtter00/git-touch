import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_contributors_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/contributor_item.dart';
import 'package:provider/provider.dart';

/// View for the contributors list. Fetching lives in
/// [GhContributorsViewModel]; this widget only creates it (once,
/// in `initState`) and binds the item template.
class GhContributorsScreen extends StatefulWidget {
  final String owner;
  final String name;
  GhContributorsScreen(this.owner, this.name);

  @override
  _GhContributorsScreenState createState() =>
      _GhContributorsScreenState();
}

class _GhContributorsScreenState extends State<GhContributorsScreen> {
  late final GhContributorsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhContributorsViewModel(
      context.read<AuthModel>(),
      widget.owner,
      widget.name,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    return ListScaffold(
      title: AppBarTitle('Contributors'),
      viewModel: _viewModel,
      itemBuilder: (v) {
        final String? login = v.login;
        return ContributorItem(
          avatarUrl: v.avatarUrl,
          commits: v.contributions,
          login: v.login,
          url: '/github/$login?tab=contributors',
        );
      },
    );
  }
}
