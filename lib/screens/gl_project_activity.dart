import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gl_project_activity_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/avatar.dart';
import 'package:git_touch/widgets/link.dart';
import 'package:provider/provider.dart';

/// View for the project activity list. Fetching lives in
/// [GlProjectActivityViewModel]; this widget only creates it
/// (once, in `initState`) and binds the item template.
class GlProjectActivityScreen extends StatefulWidget {
  final int id;
  GlProjectActivityScreen(this.id);

  @override
  _GlProjectActivityScreenState createState() =>
      _GlProjectActivityScreenState();
}

class _GlProjectActivityScreenState extends State<GlProjectActivityScreen> {
  late final GlProjectActivityViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlProjectActivityViewModel(
      context.read<AuthModel>(),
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
    return ListScaffold(
      title: AppBarTitle('Activity'),
      viewModel: _viewModel,
      itemBuilder: (data) {
        return LinkWidget(
          url: '',
          child: Container(
            padding: CommonStyle.padding,
            child: Row(
              children: <Widget>[
                Avatar(url: data.author!.avatarUrl),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: data.author!.name,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w500),
                            ),
                            TextSpan(
                                text:
                                    ' ' + data.actionName! + data.targetType!),
                          ],
                        ),
                      ),
                      Text(data.note!.body!)
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
