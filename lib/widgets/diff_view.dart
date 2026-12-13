import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/code.dart';
import 'package:provider/provider.dart';

class DiffLine {
  String? type;
  int lineNumber;
  String content;
  DiffLine({
    required this.type,
    required this.lineNumber,
    required this.content,
  });
}

class DiffChunk {
  String heading;
  List<DiffLine> lines;
  DiffChunk({required this.heading, required this.lines});
}

class DiffView extends StatelessWidget {
  final String source;
  DiffView(this.source);

  @override
  Widget build(BuildContext context) {
    final code = Provider.of<CodeModel>(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final lines = source.split('\n');
    final chunks = <DiffChunk>[];
    var offset = 0;
    for (final line in lines) {
      if (line.startsWith('@@')) {
        chunks.add(DiffChunk(heading: line, lines: []));
        offset = int.parse(line.substring(4).split(',')[0]);
      } else {
        chunks.last.lines.add(DiffLine(
          type: line.isEmpty ? null : line[0],
          lineNumber: offset,
          content: line,
        ));
        offset++;
      }
    }

    return DefaultTextStyle(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var c in chunks)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.heading,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
                for (var l in c.lines)
                  Text(
                    l.content,
                    style: textTheme.bodyMedium?.copyWith(
                      backgroundColor: l.type == '-'
                          ? scheme.errorContainer
                          : l.type == '+'
                              ? scheme.tertiaryContainer
                              : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
      // Code/diff text keeps the user-chosen code font; base
      // size/color come from the M3 bodyMedium role.
      style: textTheme.bodyMedium!.copyWith(
        fontFamily: code.fontFamilyUsed,
        color: scheme.onSurface,
      ),
    );
  }
}
