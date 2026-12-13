import 'package:material_ui/material_ui.dart';

import 'package:git_touch/scaffolds/tab.dart';
import 'package:git_touch/scaffolds/utils.dart';
import 'package:git_touch/viewmodels/tab_view_model.dart';
export 'package:git_touch/viewmodels/tab_view_model.dart';

/// View for tabbed screens: binds a [TabViewModel] (the old
/// `TabStatefulScaffold`'s state logic) to [TabScaffold].
///
/// `bodyBuilder` keeps its old `(payload, activeTab)` signature;
/// the `fetchData:` delegate moved into each screen's ViewModel
/// (`fetchTab`), and tab switches now issue
/// `viewModel.selectTabCommand`. The State below exists only to
/// issue the first load (`viewModel.initialize()`).
class TabViewScaffold<T> extends StatefulWidget {
  final Widget title;
  final Widget Function(T payload, int activeTab) bodyBuilder;
  final TabViewModel<T> viewModel;
  final List<String> tabs;
  final Widget Function(T payload, void Function() refresh)? actionBuilder;

  TabViewScaffold({
    required this.title,
    required this.bodyBuilder,
    required this.viewModel,
    required this.tabs,
    this.actionBuilder,
  });

  @override
  _TabViewScaffoldState<T> createState() => _TabViewScaffoldState<T>();
}

class _TabViewScaffoldState<T> extends State<TabViewScaffold<T>> {
  TabViewModel<T> get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    viewModel.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        final payload = viewModel.payload;
        return TabScaffold(
          title: widget.title,
          action: (widget.actionBuilder == null || payload == null)
              ? null
              : widget.actionBuilder!(
                  payload, viewModel.refreshCommand.execute),
          tabs: widget.tabs,
          activeTab: viewModel.activeTab,
          onTabSwitch: (selected) {
            viewModel.selectTabCommand.execute(selected);
          },
          onRefresh: viewModel.refreshCommand.execute,
          body: ErrorLoadingWrapper(
            bodyBuilder: () =>
                widget.bodyBuilder(payload!, viewModel.activeTab),
            error: viewModel.errorMessage,
            loading: payload == null,
            reload: viewModel.refreshCommand.execute,
          ),
        );
      },
    );
  }
}
