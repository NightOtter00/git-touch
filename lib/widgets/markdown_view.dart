import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:git_touch/models/code.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/widgets/html_view.dart';
import 'package:provider/provider.dart';
import 'package:uri/uri.dart';
import 'package:path/path.dart' as path;

/// True for SVG images: explicit `.svg` path, or badge services
/// that serve SVG without a suffix (img.shields.io defaults to
/// SVG). Raster decoding of SVG bytes fails with
/// "Invalid image data".
bool _isSvgImageUri(Uri uri) {
  if (uri.path.toLowerCase().endsWith('.svg')) return true;
  if (uri.host == 'img.shields.io') return true;
  // shields-style "format=svg" / explicit svg requests
  final format = uri.queryParameters['format'];
  return format != null && format.toLowerCase() == 'svg';
}

class MarkdownViewData {
  final Future<String> future;
  MarkdownViewData(
    BuildContext context, {
    required Future<String> Function() md,
    required Future<String> Function() html,
  }) : future = context.read<ThemeModel>().shouldUseMarkdownFlutterView
            ? md()
            : html();

  /// ViewModel-friendly constructor: takes the [ThemeModel] service
  /// directly (injected) instead of a `BuildContext`, which a
  /// ViewModel must never hold.
  MarkdownViewData.fromTheme(
    ThemeModel theme, {
    required Future<String> Function() md,
    required Future<String> Function() html,
  }) : future = theme.shouldUseMarkdownFlutterView ? md() : html();
}

class MarkdownView extends StatelessWidget {
  final MarkdownViewData? data;
  MarkdownView(this.data);

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeModel>(context);

    if (data?.future == null) return Container();

    if (theme.shouldUseMarkdownFlutterView) {
      return FutureBuilder<String>(
        future: data!.future,
        builder: (context, snapshot) {
          if (snapshot.data == null) {
            return Container();
          } else {
            return MarkdownFlutterView(snapshot.data);
          }
        },
      );
    } else {
      return FutureBuilder<String>(
        future: data!.future,
        builder: (context, snapshot) {
          if (snapshot.data == null) {
            return Container();
          } else {
            return MarkdownWebView(snapshot.data);
          }
        },
      );
    }
  }
}

// TODO: Safari table width
class MarkdownWebView extends StatelessWidget {
  final String? html;
  MarkdownWebView(this.html);

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeModel>(context);
    var css = theme.markdownCss ?? '';
    if (theme.brightness == Brightness.dark) {
      css += '''
html {
  background-color: #000;
}
.markdown-body {
  filter:invert(100%);
}
.markdown-body img {
  filter:invert(100%);
}
''';
    }
    return HtmlView(html!, cssText: css);
  }
}

class MarkdownFlutterView extends StatelessWidget {
  final String? text;
  final List<String>? basePaths;
  final EdgeInsetsGeometry padding;

  MarkdownFlutterView(
    this.text, {
    this.basePaths,
    this.padding = const EdgeInsets.all(12),
  });

  static Map<String, String?>? matchPattern(String url, String pattern) {
    var uri = Uri.parse(url);
    return UriParser(UriTemplate(pattern)).match(uri)?.parameters;
  }

  @override
  Widget build(BuildContext context) {
    final code = Provider.of<CodeModel>(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final _basicStyle = textTheme.bodyLarge!.copyWith(
        color: scheme.onSurface, height: 1.5);
    final _hStyle =
        _basicStyle.copyWith(fontWeight: FontWeight.w600, height: 1.25);

    return Container(
      padding: padding,
      child: MarkdownBody(
        data: text!,
        selectable: true,
        imageBuilder: (uri, title, alt) {
          if (uri.scheme == 'http' || uri.scheme == 'https') {
            // README badges (shields.io and friends) are SVG, often
            // without a .svg suffix (img.shields.io serves SVG by
            // default): Image.network can't decode them
            // ("Invalid image data"), so route them to SvgPicture.
            if (_isSvgImageUri(uri)) {
              return SvgPicture.network(
                uri.toString(),
                placeholderBuilder: (context) =>
                    SizedBox(width: 60, height: 20),
              );
            }
            return Image.network(
              uri.toString(),
              // Undecodable/404/redirected-to-HTML responses must
              // not spam the framework error handler.
              errorBuilder: (context, error, stackTrace) {
                final label = alt ?? title;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.image_not_supported_outlined,
                        size: 16, color: scheme.onSurfaceVariant),
                    if (label != null && label.isNotEmpty) ...[
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(label,
                            style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant)),
                      ),
                    ],
                  ],
                );
              },
            );
          } else {
            return Container(); // TODO: relative path image
          }
        },
        onTapLink: (text, url, title) {
          final theme = context.read<ThemeModel>();

          if (basePaths != null &&
              !url!.startsWith('https://') &&
              !url.startsWith('http://')) {
            // Treat as relative path

            final x = basePaths!.sublist(3).join('/');
            var y = path.join(x, url);
            if (y.startsWith('/')) y = y.substring(1);

            theme.push(context,
                '/${basePaths![0]}/${basePaths![1]}/${basePaths![2]}?path=${y.urlencode}');
            return;
          }

          // TODO: Relative paths
          if (url!.startsWith('https://github.com')) {
            const matchedPaths = [
              '/{owner}/{name}/pull/{number}',
              '/{owner}/{name}/issues/{number}',
              '/{owner}/{name}',
              '/{login}'
            ];
            for (var p in matchedPaths) {
              final m = matchPattern(url, p);
              if (m != null) {
                theme.push(context,
                    url.replaceFirst(RegExp(r'https://github.com'), '/github'));
                return;
              }
            }
          }

          launchUrl(url);
        },
        styleSheet: MarkdownStyleSheet(
          a: _basicStyle.copyWith(color: Theme.of(context).colorScheme.primary),
          p: _basicStyle,
          code: _basicStyle.copyWith(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            fontSize: 16 * 0.85,
            height: 1.45,
            fontFamily: code.fontFamilyUsed,
          ),
          h1: textTheme.headlineLarge?.copyWith(color: scheme.onSurface),
          h2: textTheme.headlineMedium?.copyWith(color: scheme.onSurface),
          h3: textTheme.headlineSmall?.copyWith(color: scheme.onSurface),
          h4: _hStyle,
          h5: textTheme.titleSmall?.copyWith(color: scheme.onSurface),
          h6: _hStyle.copyWith(
              fontSize: 16 * 0.85, color: scheme.onSurfaceVariant),
          em: _basicStyle.copyWith(fontStyle: FontStyle.italic),
          strong: _basicStyle.copyWith(fontWeight: FontWeight.w600),
          del: const TextStyle(decoration: TextDecoration.lineThrough),
          blockquote: _basicStyle.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          img: _basicStyle,
          checkbox: _basicStyle,
          blockSpacing: 16,
          listIndent: 32,
          listBullet: _basicStyle,
          // tableHead: _basicStyle,
          tableBody: _basicStyle,
          // tableHeadAlign: TextAlign.center,
          // tableBorder: TableBorder.all(color: Colors.grey.shade300, width: 0),
          // tableColumnWidth: const FlexColumnWidth(),
          // tableCellsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          blockquotePadding: EdgeInsets.symmetric(horizontal: 16),
          blockquoteDecoration: BoxDecoration(
            border: Border(
                left: BorderSide(color: scheme.outlineVariant, width: 4)),
          ),
          codeblockPadding: EdgeInsets.all(16),
          codeblockDecoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(3),
          ),
          horizontalRuleDecoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                width: 4,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
        ),
        // syntaxHighlighter: , // TODO:
      ),
    );
  }
}
