import 'package:material_ui/material_ui.dart';

class ErrorReload extends StatelessWidget {
  final String text;
  final Function onTap;

  ErrorReload({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      child: Column(
        children: <Widget>[
          Text(
            'Woops, something bad happened. Error message:',
            style: textTheme.bodyLarge,
          ),
          Padding(padding: EdgeInsets.only(top: 10)),
          Text(
            text,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.error,
              fontWeight: FontWeight.w300,
            ),
          ),
          Padding(padding: EdgeInsets.only(top: 10)),
          FilledButton(
            child: Text('Reload'),
            onPressed: onTap as void Function()?,
          ),
        ],
      ),
    );
  }
}
