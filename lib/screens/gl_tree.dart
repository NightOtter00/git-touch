import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gl_tree_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/object_tree.dart';
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:provider/provider.dart';

/// View for the file tree list. Fetching lives in
/// [GlTreeViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template (the download URL
/// reads the active account domain from the ViewModel's auth).
class GlTreeScreen extends StatefulWidget {
  final int id;
  final String ref;
  final String? path;
  GlTreeScreen(this.id, this.ref, {this.path});

  @override
  _GlTreeScreenState createState() => _GlTreeScreenState();
}

class _GlTreeScreenState extends State<GlTreeScreen> {
  late final GlTreeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlTreeViewModel(
      context.read<AuthModel>(),
      widget.id,
      widget.ref,
      path: widget.path,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final ref = widget.ref;
    final path = widget.path;
    return ListScaffold(
      title: AppBarTitle(path ?? 'Files'),
      viewModel: _viewModel,
      itemBuilder: (item) {
        return ObjectTreeItem(
          type: item.type,
          name: item.name,
          downloadUrl:
              '${_viewModel.auth.activeAccount!.domain}/api/v4/projects/$id/repository/files/${item.path.urlencode}/raw?ref=master', // TODO:
          url: (() {
            switch (item.type) {
              case 'tree':
                return '/gitlab/projects/$id/tree/$ref?path=${item.path.urlencode}';
              case 'blob':
                return '/gitlab/projects/$id/blob/$ref?path=${item.path.urlencode}';
              default:
                return null;
            }
          })(),
        );
      },
    );
  }
}
