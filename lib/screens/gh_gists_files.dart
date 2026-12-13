import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/viewmodels/gh_gists_files_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/object_tree.dart';
import 'package:git_touch/widgets/table_view.dart';
import 'package:provider/provider.dart';

/// View for the gist files. Fetching lives in
/// [GhGistsFilesViewModel]; this widget only creates it (once,
/// in `initState`) and binds the body template.
class GhGistsFilesScreen extends StatefulWidget {
  final String id;
  final String login;
  GhGistsFilesScreen(this.login, this.id);

  @override
  _GhGistsFilesScreenState createState() => _GhGistsFilesScreenState();
}

class _GhGistsFilesScreenState extends State<GhGistsFilesScreen> {
  late final GhGistsFilesViewModel _viewModel;
  String get login => widget.login;
  String get id => widget.id;

  @override
  void initState() {
    super.initState();
    _viewModel = GhGistsFilesViewModel(
      context.read<AuthModel>(),
      widget.login,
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
    return RefreshScaffold(
      title: AppBarTitle('Files'),
      viewModel: _viewModel,
      bodyBuilder: (payload, _) {
        return TableView(
          items: payload.files.values.map((file) {
            final uri = Uri(
              path: '/github/$login/gists/$id/${file.filename}',
              queryParameters: {
                'content': file.content ?? '',
              },
            ).toString();
            return ObjectTreeItem(
              url: uri,
              type: 'file',
              name: file.filename,
              downloadUrl: null,
              size: file.size,
            );
          }),
        );
      },
    );
  }
}
