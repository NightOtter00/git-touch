import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_pulls_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/issue_item.dart';
import 'package:git_touch/widgets/label.dart';
import 'package:provider/provider.dart';

/// View for the pull requests list. Fetching lives in
/// [GhPullsViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhPullsScreen extends StatefulWidget {
  final String owner;
  final String name;
  GhPullsScreen(this.owner, this.name);

  @override
  _GhPullsScreenState createState() => _GhPullsScreenState();
}

class _GhPullsScreenState extends State<GhPullsScreen> {
  late final GhPullsViewModel _viewModel;
  String get owner => widget.owner;
  String get name => widget.name;

  @override
  void initState() {
    super.initState();
    _viewModel = GhPullsViewModel(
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
      title: AppBarTitle('Pull requests'),
      viewModel: _viewModel,
      itemBuilder: (GhIssueItem p) => IssueItem(
        isPr: true,
        author: p.author?.login,
        avatarUrl: p.author?.avatarUrl,
        commentCount: p.comments,
        subtitle: '#${p.number}',
        title: p.title,
        updatedAt: p.updatedAt,
        labels: p.labels.isEmpty
            ? null
            : Wrap(spacing: 4, runSpacing: 4, children: [
                for (var label in p.labels)
                  MyLabel(name: label.name, cssColor: label.color)
              ]),
        url: '/github/$owner/$name/pull/${p.number}',
      ),
    );
  }
}
