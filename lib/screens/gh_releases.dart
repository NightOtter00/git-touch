import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_releases_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/release_item.dart';
import 'package:provider/provider.dart';

/// View for the releases list. Fetching lives in
/// [GhReleasesViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhReleasesScreen extends StatefulWidget {
  final String owner;
  final String name;
  GhReleasesScreen(this.owner, this.name);

  @override
  _GhReleasesScreenState createState() => _GhReleasesScreenState();
}

class _GhReleasesScreenState extends State<GhReleasesScreen> {
  late final GhReleasesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhReleasesViewModel(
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

  @override
  Widget build(BuildContext context) {
    return ListScaffold(
      title: AppBarTitle("Releases"),
      viewModel: _viewModel,
      itemBuilder: (GhReleaseItem v) {
        return ReleaseItem.rest(v);
      },
    );
  }
}
