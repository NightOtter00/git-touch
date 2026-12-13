
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/scaffolds/common.dart';
import 'package:git_touch/scaffolds/utils.dart';

class TabScaffold extends StatelessWidget {
  final Widget title;
  final Widget body;
  final Widget? action;
  final void Function() onRefresh;
  final List<String> tabs;
  final int activeTab;
  final Function(int index) onTabSwitch;

  TabScaffold({
    required this.title,
    required this.body,
    this.action,
    required this.onRefresh,
    required this.tabs,
    required this.activeTab,
    required this.onTabSwitch,
  });

  Widget _buildTitle(BuildContext context) {
    // M3 segmented button in the app bar (replaces the compat
    // sliding segmented control).
    return Row(
      children: [
        Expanded(
          child: SegmentedButton<int>(
            segments: tabs
                .asMap()
                .entries
                .map((e) => ButtonSegment<int>(
                      value: e.key,
                      label: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(e.value),
                      ),
                    ))
                .toList(),
            selected: <int>{activeTab},
            showSelectedIcon: false,
            onSelectionChanged: (selected) {
              if (selected.isEmpty) return;
              onTabSwitch(selected.first);
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scaffold = CommonScaffold(
      title: _buildTitle(context),
      body: RefreshWrapper(body: body, onRefresh: onRefresh),
      bottom: TabBar(
        onTap: onTabSwitch,
        tabs: tabs.map((text) => Tab(text: text.toUpperCase())).toList(),
      ),
    );

    return DefaultTabController(
      length: tabs.length,
      child: scaffold,
    );
  }
}
