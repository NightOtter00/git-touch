import 'package:material_ui/material_ui.dart';
import 'package:git_touch/scaffolds/single.dart';
import 'package:git_touch/viewmodels/not_found_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';

/// View for the not-found route. Pure presentation: the texts are
/// localised here (they need a `BuildContext`), while the lifecycle
/// follows the migrated screens — [NotFoundViewModel] is created in
/// `initState`, disposed with the State and bound via
/// `AnimatedBuilder`.
class NotFoundScreen extends StatefulWidget {
  @override
  _NotFoundScreenState createState() => _NotFoundScreenState();
}

class _NotFoundScreenState extends State<NotFoundScreen> {
  late final NotFoundViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = NotFoundViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return SingleScaffold(
          title: AppBarTitle('Not Found'),
          body: Text('Oops, this page is not implemented yet.'),
        );
      },
    );
  }
}
