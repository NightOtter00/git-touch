
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/utils/utils.dart';
import 'link.dart';

class EntryItem extends StatelessWidget {
  final int? count;
  final String text;
  final String? url;

  EntryItem({
    required this.text,
    this.count,
    this.url,
  });

  @override
  Widget build(BuildContext context) {

    return Expanded(
      child: LinkWidget(
        url: url,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: <Widget>[
              Text(
                count == null ? '?' : numberFormat.format(count),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
              ),
              Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500),
              )
            ],
          ),
        ),
      ),
    );
  }
}
