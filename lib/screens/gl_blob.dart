import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gl_blob_view_model.dart';
import 'package:git_touch/widgets/action_entry.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/blob_view.dart';
import 'package:provider/provider.dart';

/// View for a GitLab file. Fetching lives in [GlBlobViewModel];
/// this widget only creates it (once, in `initState`) and binds
/// the payload to [BlobView].
class GlBlobScreen extends StatefulWidget {
  final int id;
  final String ref;
  final String? path;
  GlBlobScreen(this.id, this.ref, {this.path});

  @override
  _GlBlobScreenState createState() => _GlBlobScreenState();
}

class _GlBlobScreenState extends State<GlBlobScreen> {
  late final GlBlobViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlBlobViewModel(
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
    return RefreshScaffold(
      title: AppBarTitle(widget.path ?? ''),
      viewModel: _viewModel,
      action: ActionEntry(iconData: Ionicons.cog, url: '/choose-code-theme'),
      bodyBuilder: (data, _) {
        return BlobView(widget.path, base64Text: data.content);
      },
    );
  }
}
