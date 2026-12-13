import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gl_issues_view_model.dart';
import 'package:git_touch/widgets/action_entry.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/issue_item.dart';
import 'package:git_touch/widgets/label.dart';
import 'package:provider/provider.dart';

/// View for the issues list. Fetching lives in
/// [GlIssuesViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GlIssuesScreen extends StatefulWidget {
  final String id;
  final String? prefix;
  GlIssuesScreen(this.id, {this.prefix});

  @override
  _GlIssuesScreenState createState() => _GlIssuesScreenState();
}

class _GlIssuesScreenState extends State<GlIssuesScreen> {
  late final GlIssuesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlIssuesViewModel(
      context.read<AuthModel>(),
      widget.id,
      prefix: widget.prefix,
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
      title: AppBarTitle('Issues'),
      viewModel: _viewModel,
      actionBuilder: () => ActionEntry(
        iconData: Octicons.plus,
        url: '/gitlab/projects/${widget.id}/issues/new',
      ),
      itemBuilder: (p) => IssueItem(
        author: p.author!.username,
        avatarUrl: p.author!.avatarUrl,
        commentCount: p.userNotesCount,
        subtitle: '#' + p.iid.toString(),
        title: p.title,
        updatedAt: p.updatedAt,
        labels: p.labels!.isEmpty
            ? null
            : Wrap(spacing: 4, runSpacing: 4, children: [
                for (var label in p.labels!)
                  MyLabel(name: label, cssColor: '#428BCA')
              ]),
        url: '/gitlab/projects/${p.projectId}/issues/${p.iid}',
      ),
    );
  }
}
