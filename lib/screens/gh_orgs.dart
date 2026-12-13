import 'package:material_ui/material_ui.dart';

import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_orgs_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/user_item.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/models/auth.dart';

/// View for the user organizations list. Fetching lives in
/// [GhUserOrganizationViewModel]; this widget only creates it
/// (once, in `initState`) and binds the item template.
class GhUserOrganizationScreen extends StatefulWidget {
  final String login;
  GhUserOrganizationScreen(this.login);

  @override
  _GhUserOrganizationScreenState createState() =>
      _GhUserOrganizationScreenState();
}

class _GhUserOrganizationScreenState
    extends State<GhUserOrganizationScreen> {
  late final GhUserOrganizationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhUserOrganizationViewModel(
      context.read<AuthModel>(),
      widget.login,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    return ListScaffold(
      title: AppBarTitle('Organizations'),
      viewModel: _viewModel,
      itemBuilder: (v) {
        return UserItem.github(
          avatarUrl: v.avatarUrl,
          login: v.login,
          name: null, // TODO: organization name
          bio: v.description == null ? null : Text(v.description!),
        );
      },
    );
  }
}
