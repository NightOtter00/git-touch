import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_events_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/widgets/event_item.dart';

/// View for the user events list. Fetching lives in
/// [GhEventsViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhEventsScreen extends StatefulWidget {
  final String login;
  GhEventsScreen(this.login);

  @override
  _GhEventsScreenState createState() => _GhEventsScreenState();
}

class _GhEventsScreenState extends State<GhEventsScreen> {
  late final GhEventsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhEventsViewModel(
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
  Widget build(context) {
    return ListScaffold(
      title: AppBarTitle('Events'),
      viewModel: _viewModel,
      itemBuilder: (payload) => EventItem(payload),
    );
  }
}
