import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/scaffolds/common.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gl_issue_form_view_model.dart';
import 'package:provider/provider.dart';

/// View for submitting a GitLab issue. Fields/submit live in
/// [GlIssueFormViewModel]; this widget only binds the inputs
/// and handles navigation after a successful submit.
class GlIssueFormScreen extends StatefulWidget {
  final int id;
  GlIssueFormScreen(this.id);

  @override
  _GlIssueFormScreenState createState() => _GlIssueFormScreenState();
}

class _GlIssueFormScreenState extends State<GlIssueFormScreen> {
  late final GlIssueFormViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlIssueFormViewModel(
      context.read<AuthModel>(),
      widget.id,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeModel>(context);
    return CommonScaffold(
      title: Text('Submit an issue'),
      body: Column(
        children: <Widget>[
          Padding(
            padding: CommonStyle.padding,
            child: TextField(
              decoration: InputDecoration(hintText: 'Title'),
              onChanged: (v) {
                _viewModel.title = v;
              },
            ),
          ),
          Padding(
            padding: CommonStyle.padding,
            child: TextField(
              decoration: InputDecoration(hintText: 'Body'),
              onChanged: (v) {
                _viewModel.body = v;
              },
              maxLines: 10,
            ),
          ),
          FilledButton(
            child: Text('Submit'),
            onPressed: () async {
              await _viewModel.submitCommand.execute();
              if (!context.mounted) return;
              if (_viewModel.hasError) {
                await theme.showConfirm(
                    context, Text(_viewModel.errorMessage));
                return;
              }
              final res = _viewModel.createdIssue!;
              await theme.push(
                context,
                '/gitlab/projects/${widget.id}/issues/${res.iid}',
                replace: true,
              );
            },
          ),
        ],
      ),
    );
  }
}
