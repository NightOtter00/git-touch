import 'package:material_ui/material_ui.dart';

import 'package:git_touch/scaffolds/common.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/paged_list_view_model.dart';
import 'package:git_touch/widgets/error_reload.dart';
import 'package:git_touch/widgets/loading.dart';
import 'package:git_touch/widgets/empty.dart';
export 'package:git_touch/utils/utils.dart';
export 'package:git_touch/viewmodels/paged_list_view_model.dart';

/// View for paged lists: binds a [PagedListViewModel] (the old
/// `ListStatefulScaffold`'s state logic) to the list widgets.
///
/// The only state left in the View is the [ScrollController] (a pure
/// UI concern: it translates "scrolled near the bottom" into the
/// ViewModel's `loadMoreCommand`). Formerly named
/// `ListStatefulScaffold`; the `fetch:` delegate moved into each
/// screen's ViewModel (`fetchPage`).
class ListScaffold<T, K> extends StatefulWidget {
  final Widget title;
  final Widget Function()? actionBuilder;
  final Widget Function(T payload) itemBuilder;
  final PagedListViewModel<T, K> viewModel;

  ListScaffold({
    required this.title,
    required this.viewModel,
    required this.itemBuilder,
    this.actionBuilder,
  });

  @override
  _ListScaffoldState<T, K> createState() => _ListScaffoldState<T, K>();
}

class _ListScaffoldState<T, K> extends State<ListScaffold<T, K>> {
  ScrollController _controller = ScrollController();

  PagedListViewModel<T, K> get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    widget.viewModel.initialize();
    _controller.addListener(() {
      if (_controller.position.maxScrollExtent - _controller.offset < 100 &&
          !_controller.position.outOfRange &&
          !viewModel.isLoading &&
          !viewModel.isLoadingMore &&
          viewModel.hasMore != false) {
        viewModel.loadMoreCommand.execute();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildItem(BuildContext context, int index) {
    if (index == 2 * viewModel.items.length) {
      if (viewModel.hasMore != false) {
        return Loading(more: true);
      } else {
        return Container();
      }
    } else if (index % 2 == 1) {
      return CommonStyle.border;
    } else {
      return widget.itemBuilder(viewModel.items[index ~/ 2]);
    }
  }

  Widget _buildMaterialSliver() {
    if (viewModel.errorMessage.isNotEmpty) {
      return SliverToBoxAdapter(
        child: ErrorReload(
            text: viewModel.errorMessage,
            onTap: viewModel.refreshCommand.execute),
      );
    } else if (viewModel.isLoading && viewModel.items.isEmpty) {
      return SliverToBoxAdapter(child: Loading(more: false));
    } else if (viewModel.items.isEmpty) {
      return SliverToBoxAdapter(child: EmptyWidget());
    } else {
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          _buildItem,
          childCount: 2 * viewModel.items.length + 1,
        ),
      );
    }
  }

  Widget _buildBody() {
    // Modern Flutter has no sliver refresh control; wrapping the
    // scroll view in RefreshIndicator replaces it.
    return RefreshIndicator(
      onRefresh: viewModel.refreshCommand.execute,
      child: Scrollbar(
        controller: _controller,
        child: CustomScrollView(
          controller: _controller,
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildMaterialSliver(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        return CommonScaffold(
          title: widget.title,
          body: _buildBody(),
          action: widget.actionBuilder?.call(),
        );
      },
    );
  }
}
