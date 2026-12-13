import 'package:material_ui/material_ui.dart';
import 'package:git_touch/scaffolds/common.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gh_gist_object_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/blob_view.dart';
import 'package:git_touch/widgets/action_entry.dart';

/// View for a gist file object. The original screen had no
/// fetch, only presentation of the parameters passed to it;
/// those live in [GistObjectViewModel].
class GistObjectScreen extends StatefulWidget {
  final String login;
  final String id;
  final String file;
  final String? raw;
  final String? content;

  GistObjectScreen(this.login, this.id, this.file, {this.raw, this.content});

  @override
  _GistObjectScreenState createState() => _GistObjectScreenState();
}

class _GistObjectScreenState extends State<GistObjectScreen> {
  late final GistObjectViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GistObjectViewModel(
      widget.login,
      widget.id,
      widget.file,
      raw: widget.raw,
      content: widget.content,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
        title: AppBarTitle(_viewModel.file),
        action: ActionEntry(
          iconData: Ionicons.cog,
          url: '/choose-code-theme',
        ),
        body: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: BlobView(
              _viewModel.file,
              text: _viewModel.content,
            )));
  }
}
