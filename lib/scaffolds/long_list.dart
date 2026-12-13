import 'package:material_ui/material_ui.dart';

import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/long_list_view_model.dart';
import '../widgets/loading.dart';
import '../widgets/link.dart';
import '../widgets/error_reload.dart';
import 'package:git_touch/scaffolds/common.dart';
export 'package:git_touch/viewmodels/long_list_view_model.dart';

/// View for issue/pull-request long lists: binds a
/// [LongListViewModel] (the old `LongListStatefulScaffold`'s state
/// logic).
///
/// The `onRefresh:`/`onLoadMore:` delegates moved into the screen's
/// ViewModel (`fetchRefresh`/`fetchLoadMore`); "load more" now
/// issues `viewModel.loadMoreCommand`. Formerly named
/// `LongListStatefulScaffold`. The State below exists only to issue
/// the first load (`viewModel.initialize()`) and own the scroll
/// controller shared by the M3 `Scrollbar` and the scroll view.
class LongListScaffold<T, K> extends StatefulWidget {
  final Widget title;
  final Widget Function(T t)? trailingBuilder;
  final Widget Function(T t) headerBuilder;
  final Widget Function(K k) itemBuilder;
  final LongListViewModel<T, K> viewModel;

  LongListScaffold({
    required this.title,
    this.trailingBuilder,
    required this.headerBuilder,
    required this.itemBuilder,
    required this.viewModel,
  });

  @override
  _LongListScaffoldState<T, K> createState() => _LongListScaffoldState<T, K>();
}

class _LongListScaffoldState<T, K> extends State<LongListScaffold<T, K>> {
  final _controller = ScrollController();

  LongListViewModel<T, K> get viewModel => widget.viewModel;
  LongListPayload<T, K>? get payload => viewModel.payload;

  @override
  void initState() {
    super.initState();
    viewModel.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildItem(BuildContext context, int index) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final payload = viewModel.payload!;

    if (index % 2 == 1) {
      return CommonStyle.border;
    }

    int realIndex = index ~/ 2;

    if (realIndex < payload.leadingItems.length) {
      return widget.itemBuilder(payload.leadingItems[realIndex]);
    } else if (realIndex == payload.leadingItems.length) {
      var count = payload.totalCount -
          payload.leadingItems.length +
          payload.trailingItems!.length;
      return Container(
        padding: CommonStyle.padding,
        child: Center(
          child: LinkWidget(
            onTap: () {
              viewModel.loadMoreCommand.execute();
            },
            child: Container(
              padding: CommonStyle.padding,
              decoration: BoxDecoration(
                border: Border.all(color: scheme.onSurface),
              ),
              child: Column(
                children: <Widget>[
                  Text('$count hidden items',
                      style: textTheme.bodyLarge
                          ?.copyWith(color: scheme.onSurface)),
                  Padding(padding: EdgeInsets.only(top: 4)),
                  viewModel.isLoadingMore
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          'Load more...',
                          style: textTheme.bodyLarge
                              ?.copyWith(color: scheme.primary),
                        ),
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      return widget.itemBuilder(payload
          .trailingItems![realIndex - payload.leadingItems.length - 1]);
    }
  }

  int get _itemCount {
    final p = payload!;
    int count = p.leadingItems.length + p.trailingItems!.length;
    if (p.totalCount > count) {
      count++;
    }
    return 2 * count; // including bottom border
  }

  Widget _buildSliver() {
    if (viewModel.errorMessage.isNotEmpty) {
      return SliverToBoxAdapter(
          child: ErrorReload(
              text: viewModel.errorMessage,
              onTap: viewModel.refreshCommand.execute));
    } else if (viewModel.isLoading) {
      return SliverToBoxAdapter(child: Loading(more: false));
    } else {
      return SliverList(
        delegate:
            SliverChildBuilderDelegate(_buildItem, childCount: _itemCount),
      );
    }
  }

  Widget? _trailing() {
    final p = payload;
    if (p == null || widget.trailingBuilder == null) return null;
    return widget.trailingBuilder!(p.header);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        List<Widget> slivers = [];
        if (payload != null) {
          slivers.add(
            SliverToBoxAdapter(
                child: widget.headerBuilder(payload!.header)),
          );
        }
        slivers.add(_buildSliver());

        return CommonScaffold(
          title: widget.title,
          action: _trailing(),
          body: RefreshIndicator(
            onRefresh: viewModel.refreshCommand.execute,
            child: Scrollbar(
              controller: _controller,
              child: CustomScrollView(
                controller: _controller,
                physics: AlwaysScrollableScrollPhysics(),
                slivers: slivers,
              ),
            ),
          ),
        );
      },
    );
  }
}
