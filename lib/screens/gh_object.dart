
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gh_object_view_model.dart';
import 'package:git_touch/widgets/action_entry.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/blob_view.dart';
import 'package:git_touch/widgets/object_tree.dart';
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/widgets/table_view.dart';
import 'package:github/github.dart';
import 'package:provider/provider.dart';

/// View for a repository file/tree. Fetching lives in
/// [GhObjectViewModel]; this widget only creates it (once, in
/// `initState`) and binds the payload to the tree/blob templates.
class GhObjectScreen extends StatefulWidget {
  final String owner;
  final String name;
  final String ref;
  final String? path;
  final String? raw;
  GhObjectScreen(this.owner, this.name, this.ref, {this.path, this.raw});

  @override
  _GhObjectScreenState createState() => _GhObjectScreenState();
}

class _GhObjectScreenState extends State<GhObjectScreen> {
  late final GhObjectViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhObjectViewModel(
      context.read<AuthModel>(),
      widget.owner,
      widget.name,
      widget.ref,
      path: widget.path,
      raw: widget.raw,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final owner = widget.owner;
    final name = widget.name;
    final ref = widget.ref;
    final path = widget.path;
    return RefreshScaffold<RepositoryContents>(
      // canRefresh: !_isImage, // TODO:
      title: AppBarTitle(path ?? 'Files'),
      viewModel: _viewModel,
      actionBuilder: (data, _) {
        if (data.isFile) {
          return ActionEntry(
            iconData: Ionicons.cog,
            url: '/choose-code-theme',
          );
        } else {
          return null;
        }
      },
      bodyBuilder: (data, _) {
        if (data.isDirectory) {
          return TableView(
            items: data.tree!.map((v) {
              // if (item.type == 'commit') return null;
              final uri = Uri(
                path: '/github/$owner/$name/blob/$ref',
                queryParameters: {
                  'path': v.path,
                  ...(v.downloadUrl == null ? {} : {'raw': v.downloadUrl}),
                },
              ).toString();
              return ObjectTreeItem(
                name: v.name ?? '',
                type: v.type ?? '',
                url: uri.toString(),
                downloadUrl: v.downloadUrl,
                size: v.type == 'file' ? v.size : null,
              );
            }),
          );
        } else {
          // TODO: Markdown base path
          // basePaths: [owner, name, branch, ...paths]
          return BlobView(
            path,
            text: data.file!.text,
            networkUrl: data.file!.downloadUrl,
          );
        }
      },
    );
  }
}
