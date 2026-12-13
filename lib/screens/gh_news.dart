import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/notification.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_news_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/widgets/event_item.dart';
import 'package:git_touch/models/auth.dart';

/// View for the news feed. Binding/fetching lives in
/// [GhNewsViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhNewsScreen extends StatefulWidget {
  @override
  GhNewsScreenState createState() => GhNewsScreenState();
}

class GhNewsScreenState extends State<GhNewsScreen> {
  late final GhNewsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhNewsViewModel(
      context.read<AuthModel>(),
      context.read<NotificationModel>(),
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
      title: AppBarTitle('News'),
      viewModel: _viewModel,
      itemBuilder: (payload) => EventItem(payload),
    );
  }
}
