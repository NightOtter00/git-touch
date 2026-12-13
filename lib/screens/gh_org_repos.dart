import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_org_repos_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/repository_item.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

/// There are some restrictions of organization repos with OAuth
///
/// https://help.github.com/en/github/setting-up-and-managing-organizations-and-teams/restricting-access-to-your-organizations-data
///
/// So we use RESTful API here for repos of org
///
/// View for the organization repositories list. Fetching lives in
/// [GhOrgReposViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhOrgReposScreen extends StatefulWidget {
  final String owner;
  GhOrgReposScreen(this.owner);

  @override
  _GhOrgReposScreenState createState() => _GhOrgReposScreenState();
}

class _GhOrgReposScreenState extends State<GhOrgReposScreen> {
  late final GhOrgReposViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhOrgReposViewModel(
      context.read<AuthModel>(),
      widget.owner,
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
      itemBuilder: (v) {
        return RepositoryItem.gh(
          owner: v.owner!.login,
          avatarUrl: v.owner!.avatarUrl,
          name: v.name,
          description: v.description,
          starCount: v.stargazersCount,
          forkCount: v.forksCount,
          primaryLanguageName: v.language,
          primaryLanguageColor: null,
          note: 'Updated ${timeago.format(v.updatedAt!)}',
          isPrivate: v.isPrivate,
          isFork: v.isFork,
        );
      },
    );
  }
}
