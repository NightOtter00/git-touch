
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/scaffolds/common.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gh_issue_form_view_model.dart';
import 'package:provider/provider.dart';

/// View for the new-issue form. The title/body fields and the
/// create-issue call live in [GhIssueFormViewModel]; this widget
/// only forwards text changes to it and, after a successful submit,
/// navigates (replace) to the created issue.
class GhIssueFormScreen extends StatefulWidget {
  final String owner;
  final String name;
  GhIssueFormScreen(this.owner, this.name);

  @override
  _GhIssueFormScreenState createState() => _GhIssueFormScreenState();
}

class _GhIssueFormScreenState extends State<GhIssueFormScreen> {
  late final GhIssueFormViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhIssueFormViewModel(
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
              } else {
                await theme.push(
                  context,
                  '/github/${widget.owner}/${widget.name}/issues/${_viewModel.createdNumber}',
                  replace: true,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
