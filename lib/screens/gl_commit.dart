import 'package:material_ui/material_ui.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/theme_map.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/code.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gl_commit_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:provider/provider.dart';

/// View for a GitLab commit diff. Fetching lives in
/// [GlCommitViewModel]; this widget only creates it (once, in
/// `initState`) and binds the payload to the diff highlighting.
class GlCommitScreen extends StatefulWidget {
  final String id;
  final String? sha;
  GlCommitScreen(this.id, {this.sha});

  @override
  _GlCommitScreenState createState() => _GlCommitScreenState();
}

class _GlCommitScreenState extends State<GlCommitScreen> {
  late final GlCommitViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlCommitViewModel(
      context.read<AuthModel>(),
      widget.id,
      sha: widget.sha,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final codeProvider = Provider.of<CodeModel>(context);
    final theme = Provider.of<ThemeModel>(context);

    return RefreshScaffold(
      title: AppBarTitle('Commits'),
      viewModel: _viewModel,
      bodyBuilder: (items, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (var item in items)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: HighlightView(
                  item.diff!,
                  language: 'diff',
                  theme: themeMap[theme.brightness == Brightness.dark
                      ? codeProvider.themeDark
                      : codeProvider.theme]!,
                  padding: CommonStyle.padding,
                  textStyle: TextStyle(
                      fontSize: codeProvider.fontSize.toDouble(),
                      fontFamily: codeProvider.fontFamilyUsed),
                ),
              ),
          ],
        );
      },
    );
  }
}
