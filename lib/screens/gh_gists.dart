import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_gists_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/gists_item.dart';
import 'package:provider/provider.dart';

/// View for the user gists list. Fetching lives in
/// [GhGistsViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhGistsScreen extends StatefulWidget {
  final String login;
  GhGistsScreen(this.login);

  @override
  _GhGistsScreenState createState() => _GhGistsScreenState();
}

class _GhGistsScreenState extends State<GhGistsScreen> {
  late final GhGistsViewModel _viewModel;
  String get login => widget.login;

  @override
  void initState() {
    super.initState();
    _viewModel = GhGistsViewModel(
      context.read<AuthModel>(),
      widget.login,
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
      title: AppBarTitle('Gists'),
      viewModel: _viewModel,
      itemBuilder: (v) {
        final filenames = v.files.values.map((f) => f.filename).toList();
        final languages = v.files.values
            .map((f) => f.language)
            .whereType<String>()
            .toList();
        final language = languages.isNotEmpty ? languages.first : '';
        // TODO: add gist comments
        return GistsItem(
          description: v.description,
          login: login,
          filenames: filenames,
          language: language,
          avatarUrl: v.owner?.avatarUrl,
          updatedAt: v.updatedAt,
          id: v.id,
        );
      },
    );
  }
}
