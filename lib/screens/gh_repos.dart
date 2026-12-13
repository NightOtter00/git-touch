import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_repos_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/widgets/repository_item.dart';
import 'package:timeago/timeago.dart' as timeago;

/// View for the repositories list. Fetching lives in
/// [GhReposViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhRepos extends StatefulWidget {
  final String login;
  GhRepos(this.login);

  @override
  _GhReposState createState() => _GhReposState();
}

class _GhReposState extends State<GhRepos> {
  late final GhReposViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhReposViewModel(
      context.read<AuthModel>(),
      widget.login,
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
      title: AppBarTitle('Repositories'),
      viewModel: _viewModel,
      itemBuilder: (p) {
        return RepositoryItem.rest(p,
            note: p.updatedAt == null
                ? ''
                : 'Updated ${timeago.format(p.updatedAt!)}');
      },
    );
  }
}

/// View for the starred repositories list. Fetching lives in
/// [GhStarsViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhStars extends StatefulWidget {
  final String login;
  GhStars(this.login);

  @override
  _GhStarsState createState() => _GhStarsState();
}

class _GhStarsState extends State<GhStars> {
  late final GhStarsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhStarsViewModel(
      context.read<AuthModel>(),
      widget.login,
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
      title: AppBarTitle('Stars'),
      viewModel: _viewModel,
      itemBuilder: (p) {
        return RepositoryItem.rest(p,
            note: p.updatedAt == null
                ? ''
                : 'Updated ${timeago.format(p.updatedAt!)}');
      },
    );
  }
}
