import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gl_commits_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/commit_item.dart';
import 'package:provider/provider.dart';

/// View for the commits list. Fetching lives in
/// [GlCommitsViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GlCommitsScreen extends StatefulWidget {
  final String id;
  final String? prefix;
  final String? branch;
  GlCommitsScreen(this.id, {this.prefix, this.branch});

  @override
  _GlCommitsScreenState createState() => _GlCommitsScreenState();
}

class _GlCommitsScreenState extends State<GlCommitsScreen> {
  late final GlCommitsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlCommitsViewModel(
      context.read<AuthModel>(),
      widget.id,
      prefix: widget.prefix,
      branch: widget.branch,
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
      itemBuilder: (c) {
        return CommitItem(
          author: c.authorName,
          avatarUrl: null,
          avatarLink: null,
          createdAt: c.createdAt,
          message: c.message,
          url: '${widget.prefix}/commit/${c.id}', // TODO:
          // url: '/gitlab/projects/${widget.id}/commit/${c.id}', // TODO:
        );
      },
    );
  }
}
