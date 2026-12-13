import 'package:material_ui/material_ui.dart';

import 'package:git_touch/scaffolds/common.dart';
import 'package:git_touch/scaffolds/utils.dart';
import 'package:git_touch/viewmodels/refresh_view_model.dart';
export 'package:git_touch/viewmodels/refresh_view_model.dart';

/// View for single-payload pull-to-refresh screens: binds a
/// [RefreshViewModel] (the old `RefreshStatefulScaffold`'s state
/// logic) to [bodyBuilder].
///
/// `bodyBuilder`/`actionBuilder` keep their old
/// `(data, setData)` signature, where `setData` is now
/// `viewModel.setData`: mutations should move into named ViewModel
/// methods that call `setData` themselves, leaving the builder a
/// pure binding. Formerly named `RefreshStatefulScaffold`; the
/// `fetch:` delegate moved into each screen's ViewModel
/// (`fetchData`). The State below exists only to issue the first
/// load (`viewModel.initialize()`, the Page-appearing load in MAUI).
class RefreshScaffold<T> extends StatefulWidget {
  final Widget title;
  final Widget? Function(T data, void Function(T newData) setData) bodyBuilder;
  final RefreshViewModel<T> viewModel;
  final Widget? Function(T data, void Function(T newData) setData)?
      actionBuilder;
  final Widget? action;
  final canRefresh;

  RefreshScaffold({
    required this.title,
    required this.bodyBuilder,
    required this.viewModel,
    this.actionBuilder,
    this.action,
    this.canRefresh = true,
  }) : assert(actionBuilder == null || action == null);

  @override
  _RefreshScaffoldState<T> createState() => _RefreshScaffoldState<T>();
}

class _RefreshScaffoldState<T> extends State<RefreshScaffold<T>> {
  RefreshViewModel<T> get viewModel => widget.viewModel;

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
        final data = viewModel.data;

        Widget? actionWidget;
        if (widget.action != null) {
          actionWidget = widget.action;
        } else if (widget.actionBuilder != null && data != null) {
          actionWidget = widget.actionBuilder!(data, viewModel.setData);
        }

        Widget child = ErrorLoadingWrapper(
          bodyBuilder: () => widget.bodyBuilder(data!, viewModel.setData),
          error: viewModel.errorMessage,
          loading: data == null,
          reload: viewModel.refreshCommand.execute,
        );
        if (widget.canRefresh) {
          child = RefreshWrapper(
            onRefresh: viewModel.refreshCommand.execute,
            body: child,
          );
        }

        return CommonScaffold(
          title: widget.title,
          body: child,
          action: actionWidget,
        );
      },
    );
  }
}
