import 'package:material_ui/material_ui.dart';
import 'package:git_touch/widgets/link.dart';

class UserName extends StatelessWidget {
  final String? login;
  final String prefix;

  UserName(this.login, this.prefix);

  @override
  Widget build(BuildContext context) {
    return LinkWidget(
      url: '/$prefix/$login',
      child: Container(
        // padding: EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        child: Text(
          login!,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }
}
