import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_issues_view_model.dart';
import 'package:git_touch/widgets/action_entry.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/issue_item.dart';
import 'package:git_touch/widgets/label.dart';
import 'package:provider/provider.dart';

/// View for the issues list. All fetching state/logic lives in
/// [GhIssuesViewModel]; this widget only binds title, action and
/// the item template (the MAUI Page to its ViewModel BindingContext).
class GhIssuesScreen extends StatefulWidget {
  final String owner;
  final String name;
  GhIssuesScreen(this.owner, this.name);

  @override
  _GhIssuesScreenState createState() => _GhIssuesScreenState();
}

class _GhIssuesScreenState extends State<GhIssuesScreen> {
  late final GhIssuesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhIssuesViewModel(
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
    final owner = widget.owner;
    final name = widget.name;
    return ListScaffold(
      title: AppBarTitle('Issues'),
      viewModel: _viewModel,
      actionBuilder: () => ActionEntry(
        iconData: Octicons.plus,
        url: '/github/$owner/$name/issues/new',
      ),
      itemBuilder: (GhIssueItem p) {
        return IssueItem(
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
          url: '/github/$owner/$name/issues/${p.number}',
        );
      },
    );
  }
}
