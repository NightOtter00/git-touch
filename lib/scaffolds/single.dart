import 'package:material_ui/material_ui.dart';
import 'package:git_touch/scaffolds/common.dart';

class SingleScaffold extends StatefulWidget {
  final Widget title;
  final Widget body;
  final Widget? action;

  SingleScaffold({
    required this.title,
    required this.body,
    this.action,
  });

  @override
  _SingleScaffoldState createState() => _SingleScaffoldState();
}

class _SingleScaffoldState extends State<SingleScaffold> {
  // Shared Scrollbar/scroll-view controller (see RefreshWrapper).
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: widget.title,
      body: Scrollbar(
        controller: _controller,
        child: SingleChildScrollView(
          controller: _controller,
          child: widget.body,
        ),
      ),
      action: widget.action,
    );
  }
}
