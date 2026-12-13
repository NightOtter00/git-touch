
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/widgets/error_reload.dart';
import 'package:git_touch/widgets/loading.dart';

class RefreshWrapper extends StatefulWidget {
  final Widget body;
  final void Function() onRefresh;

  RefreshWrapper({
    required this.onRefresh,
    required this.body,
  });

  @override
  _RefreshWrapperState createState() => _RefreshWrapperState();
}

class _RefreshWrapperState extends State<RefreshWrapper> {
  // Shared between the Scrollbar and the scroll view: without a
  // matched controller the Scrollbar falls back to the
  // PrimaryScrollController and asserts in debug builds
  // ("Scrollbar's ScrollController has no ScrollPosition attached").
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: widget.onRefresh as Future<void> Function(),
      child: Scrollbar(
        controller: _controller,
        child: CustomScrollView(
          controller: _controller,
          physics: AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            SliverToBoxAdapter(child: widget.body),
          ],
        ),
      ),
    );
  }
}

class ErrorLoadingWrapper extends StatelessWidget {
  final String error;
  final bool loading;
  final void Function() reload;
  final Widget? Function() bodyBuilder;

  ErrorLoadingWrapper({
    required this.error,
    required this.loading,
    required this.reload,
    required this.bodyBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (error.isNotEmpty) {
      return ErrorReload(text: error, onTap: reload);
    }

    if (loading) {
      return Loading();
    }

    return bodyBuilder()!;
  }
}
