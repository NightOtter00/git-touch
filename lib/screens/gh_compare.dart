import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/viewmodels/gh_compare_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/widgets/files_item.dart';
import 'package:git_touch/widgets/action_button.dart';

/// View for the comparison screen. Fetching lives in
/// [GhComparisonViewModel]; this widget only creates it (once,
/// in `initState`) and binds the body template.
class GhComparisonScreen extends StatefulWidget {
  final String owner;
  final String name;
  final String before;
  final String head;
  GhComparisonScreen(this.owner, this.name, this.before, this.head);

  @override
  _GhComparisonScreenState createState() => _GhComparisonScreenState();
}

class _GhComparisonScreenState extends State<GhComparisonScreen> {
  late final GhComparisonViewModel _viewModel;
  String get owner => widget.owner;
  String get name => widget.name;
  String get before => widget.before;
  String get head => widget.head;

  @override
  void initState() {
    super.initState();
    _viewModel = GhComparisonViewModel(
      context.read<AuthModel>(),
      widget.owner,
      widget.name,
      widget.before,
      widget.head,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    return RefreshScaffold(
      title: AppBarTitle('Files'),
      viewModel: _viewModel,
      actionBuilder: (dynamic v, _) {
        return ActionButton(
          title: 'Actions',
          items: [
            ...ActionItem.getUrlActions(
                'https://github.com/$owner/$name/compare/$before...$head'),
          ],
        );
      },
      bodyBuilder: (dynamic v, _) {
        return Wrap(
          children: v
              .map<Widget>((vs) => FilesItem(
                    filename: vs.filename,
                    additions: vs.additions,
                    deletions: vs.deletions,
                    status: vs.status,
                    patch: vs.patch ?? "No text to be shown here",
                  ))
              .toList(),
        );
      },
    );
  }
}
