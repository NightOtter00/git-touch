import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_files_view_model.dart';
import 'package:git_touch/widgets/action_button.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/widgets/files_item.dart';

/// View for the pull-request files list. Fetching lives in
/// [GhFilesViewModel]; this widget only creates it (once, in
/// `initState`) and binds title, action and the item template.
class GhFilesScreen extends StatefulWidget {
  final String owner;
  final String name;
  final int pullNumber;
  GhFilesScreen(this.owner, this.name, this.pullNumber);

  @override
  _GhFilesScreenState createState() => _GhFilesScreenState();
}

class _GhFilesScreenState extends State<GhFilesScreen> {
  late final GhFilesViewModel _viewModel;
  String get owner => widget.owner;
  String get name => widget.name;
  int get pullNumber => widget.pullNumber;

  @override
  void initState() {
    super.initState();
    _viewModel = GhFilesViewModel(
      context.read<AuthModel>(),
      widget.owner,
      widget.name,
      widget.pullNumber,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    return ListScaffold(
      title: AppBarTitle('Files'),
      viewModel: _viewModel,
      actionBuilder: () {
        return ActionButton(
          title: 'Actions',
          items: [
            ...ActionItem.getUrlActions(
                'https://github.com/$owner/$name/pull/$pullNumber/files'),
          ],
        );
      },
      itemBuilder: (v) {
        return FilesItem(
          filename: v.filename,
          additions: v.additions,
          deletions: v.deletions,
          status: v.status,
          patch: v.patch,
        );
      },
    );
  }
}
