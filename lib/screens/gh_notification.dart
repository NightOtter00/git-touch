import 'package:material_ui/material_ui.dart';

import 'package:git_touch/scaffolds/tab_stateful.dart';
import 'package:git_touch/viewmodels/gh_notification_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/models/notification.dart';
import 'package:git_touch/models/auth.dart';
import '../widgets/notification_item.dart';
import '../widgets/list_group.dart';
import '../widgets/empty.dart';
import '../utils/utils.dart';

/// View for the notifications tabs. Fetching/grouping and the
/// mark-as-read actions live in [GhNotificationViewModel]; this
/// widget only creates it (once, in `initState`) and binds the
/// grouped notification lists.
class GhNotificationScreen extends StatefulWidget {
  @override
  GhNotificationScreenState createState() => GhNotificationScreenState();
}

class GhNotificationScreenState extends State<GhNotificationScreen> {
  late final GhNotificationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhNotificationViewModel(
      context.read<AuthModel>(),
      context.read<NotificationModel>(),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildGroupItem(
    BuildContext context,
    MapEntry<String, NotificationGroup> entry,
    Map<String, NotificationGroup> groupMap,
  ) {
    final group = entry.value;
    return ListGroup(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            group.fullName!,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
          ),
          GestureDetector(
            onTap: () async {
              await _viewModel.markRepositoryRead(group.fullName!);
            },
            child: Icon(
              Ionicons.checkmark_done,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: 24,
            ),
          ),
        ],
      ),
      items: group.items,
      itemBuilder: (dynamic item, index) {
        return NotificationItem(
          payload: item,
          markAsRead: () {
            if (mounted) {
              _viewModel.markItemAsRead(groupMap, entry.key, index);
            }
          },
        );
      },
    );
  }

  @override
  Widget build(context) {
    return TabViewScaffold<Map<String, NotificationGroup>>(
      title: AppBarTitle('Notification'),
      viewModel: _viewModel,
      tabs: [
        'Unread',
        'Participating',
        'All'
      ],
      bodyBuilder: (dynamic groupMap, activeTab) {
        if (groupMap.isEmpty) return EmptyWidget();

        return Column(
          children: [
            Padding(padding: EdgeInsets.only(top: 10)),
            ...groupMap.entries
                .map((entry) => _buildGroupItem(context, entry, groupMap))
                .toList()
          ],
        );
      },
      // actionBuilder: (_, refresh) => ActionEntry(
      //   iconData: Ionicons.checkmark_done,
      //   onTap: () async {
      //     final value = await theme.showConfirm(context, Text('Mark all as read?'));
      //     if (value) {
      //       await _viewModel.markAllRead();
      //       refresh();
      //     }
      //   },
      // ),
    );
  }
}
