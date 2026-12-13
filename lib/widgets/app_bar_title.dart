import 'package:material_ui/material_ui.dart';

class AppBarTitle extends StatelessWidget {
  final String? text;

  AppBarTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text!, overflow: TextOverflow.ellipsis);
  }
}
