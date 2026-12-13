import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_commits_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/commit_item.dart';
import 'package:provider/provider.dart';

/// View for the commits list. Fetching lives in
/// [GhCommitsViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhCommits extends StatefulWidget {
  final String owner;
  final String name;
  final String? branch;
  GhCommits(this.owner, this.name, {this.branch});

  @override
  _GhCommitsState createState() => _GhCommitsState();
}

class _GhCommitsState extends State<GhCommits> {
  late final GhCommitsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhCommitsViewModel(
      context.read<AuthModel>(),
      widget.owner,
      widget.name,
      widget.branch,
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
      title: AppBarTitle('Commits'),
      viewModel: _viewModel,
      itemBuilder: (GhCommitItem p) {
        final login = p.author?.login;
        return CommitItem(
          url: p.htmlUrl,
          avatarUrl: p.author?.avatarUrl,
          avatarLink: login == null ? null : '/github/$login',
          message: p.message.split('\n').first,
          author: login ?? p.authorName ?? '',
          createdAt: p.date,
        );
      },
    );
  }
}
