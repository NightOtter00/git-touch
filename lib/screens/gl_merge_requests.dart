import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gl_merge_requests_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/issue_item.dart';
import 'package:git_touch/widgets/label.dart';
import 'package:provider/provider.dart';

/// View for the merge requests list. Fetching lives in
/// [GlMergeRequestsViewModel]; this widget only creates it
/// (once, in `initState`) and binds the item template.
class GlMergeRequestsScreen extends StatefulWidget {
  final String id;
  final String? prefix;
  GlMergeRequestsScreen(this.id, {this.prefix});

  @override
  _GlMergeRequestsScreenState createState() => _GlMergeRequestsScreenState();
}

class _GlMergeRequestsScreenState extends State<GlMergeRequestsScreen> {
  late final GlMergeRequestsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlMergeRequestsViewModel(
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
      title: AppBarTitle('Merge Requests'),
      viewModel: _viewModel,
      itemBuilder: (p) => IssueItem(
        isPr: true,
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
        // url: '/gitlab/projects/${p.projectId}/merge_requests/${p.iid}',
        url: '${widget.prefix}/merge_requests/${p.iid}', // TODO:
      ),
    );
  }
}
