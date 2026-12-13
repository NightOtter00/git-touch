import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/gitlab.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gl_todos_view_model.dart';
import 'package:git_touch/widgets/avatar.dart';
import 'package:git_touch/widgets/link.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/models/auth.dart';

/// View for the todos list. Fetching lives in
/// [GlTodosViewModel]; this widget only creates it (once, in
/// `initState`) and binds the payload (the todo has no data
/// actions in the original screen, only navigation).
class GlTodosScreen extends StatefulWidget {
  @override
  _GlTodosScreenState createState() => _GlTodosScreenState();
}

class _GlTodosScreenState extends State<GlTodosScreen> {
  late final GlTodosViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlTodosViewModel(context.read<AuthModel>());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  InlineSpan _buildActor(BuildContext context, GitlabTodo p) {
    return TextSpan(
      text: p.author!.name,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary),
    );
  }

  InlineSpan _buildIssue(BuildContext context, GitlabTodo p) {
    return TextSpan(
      text: '${p.project!.pathWithNamespace}!${p.target!.iid}',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary),
    );
  }

  Iterable<InlineSpan> _buildItem(BuildContext context, GitlabTodo p) {
    switch (p.actionName) {
      case 'mentioned':
        return [
          _buildActor(context, p),
          TextSpan(text: ' mentioned you on ${p.targetType} '),
          _buildIssue(context, p),
        ];
      case 'build_failed':
        return [
          TextSpan(text: ' the build failed for ${p.targetType} '),
          _buildIssue(context, p),
        ];
      case 'directly_addressed':
        return [
          _buildActor(context, p),
          TextSpan(text: ' directly addressed you ${p.targetType} '),
          _buildIssue(context, p),
        ];
      case 'assigned':
        return [
          _buildActor(context, p),
          TextSpan(text: ' directly addressed you ${p.targetType} '),
          _buildIssue(context, p),
        ];
      default:
        return [
          TextSpan(text: ' action type ${p.actionName} not implemented yet')
        ];
    }
  }

  @override
  Widget build(BuildContext context) {

    return RefreshScaffold(
      title: Text('Todos'),
      viewModel: _viewModel,
      bodyBuilder: (data, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: data.map((item) {
            return LinkWidget(
              url:
                  '/projects/${item.target!.projectId}/${item.targetType == 'MergeRequest' ? 'merge_requests' : 'issue'}/${item.target!.iid}',
              child: Container(
                padding: CommonStyle.padding,
                child: Row(
                  children: <Widget>[
                    Avatar(
                        url: item.author!.avatarUrl,
                        linkUrl: '/gitlab/user/${item.author!.id}'),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                          children: [
                            ..._buildItem(context, item),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
