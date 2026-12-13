import 'package:universal_io/io.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter/gestures.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/widgets/border_view.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tuple/tuple.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;
export 'extensions.dart';
export 'package:flutter_vector_icons/flutter_vector_icons.dart'
    show Octicons, Ionicons;

class StorageKeys {
  @deprecated
  static const account = 'account';
  @deprecated
  static const github = 'github';

  static const accounts = 'accounts';
  static const iBrightness = 'brightness';
  static const codeTheme = 'code-theme';
  static const codeThemeDark = 'code-theme-dark';
  static const iCodeFontSize = 'code-font-size';
  static const codeFontFamily = 'code-font-family';
  static const iMarkdown = 'markdown';
  static const iDefaultAccount = 'default-account';
  static const locale = 'locale';

  static getDefaultStartTabKey(String platform) =>
      'default-start-tab-$platform';
}

class CommonStyle {
  static const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  static final border = BorderView();
  static const verticalGap = SizedBox(height: 18);
  static final monospace = Platform.isIOS ? 'Menlo' : 'monospace'; // FIXME:
}

Color convertColor(String? cssHex) {
  if (cssHex == null) {
    return Color(0xffededed); // Default color
  }

  if (cssHex.startsWith('#')) {
    cssHex = cssHex.substring(1);
  }
  if (cssHex.length == 3) {
    cssHex = cssHex.split('').map((char) => char + char).join('');
  }
  return Color(int.tryParse('ff' + cssHex, radix: 16) ?? 0);
}

Color getFontColorByBrightness(Color color) {
  var grayscale =
      color.r * 255.0 * 0.3 + color.g * 255.0 * 0.59 + color.b * 255.0 * 0.11;
  // Fimber.d('color: $color, $grayscale');

  var showWhite = grayscale < 128;
  return showWhite ? Colors.white : Colors.black;
}

TextSpan createLinkSpan(
  BuildContext context,
  String? text,
  String url,
) {
  final theme = Provider.of<ThemeModel>(context);
  final scheme = Theme.of(context).colorScheme;
  return TextSpan(
    text: text,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: scheme.primary,
      fontWeight: FontWeight.w600,
    ),
    recognizer: TapGestureRecognizer()
      ..onTap = () {
        theme.push(context, url);
      },
  );
}

Tuple2<String, String> parseRepositoryFullName(String fullName) {
  final ls = fullName.split('/');
  assert(ls.length == 2);
  return Tuple2(ls[0], ls[1]);
}

/// Semantic GitHub state colors (open/closed/merged) from the
/// API data — not theme colors. Values are Primer's
/// green600/red600/purple500.
class GithubStateColors {
  static const open = Color(0xff2cbe4e);
  static const closed = Color(0xffcf222e);
  static const merged = Color(0xff8250df);
}

// final pageSize = 5;
final PAGE_SIZE = 30;

List<T> join<T>(T seperator, List<T> xs) {
  List<T> result = [];
  xs.asMap().forEach((index, x) {
    if (x == null) return;

    result.add(x);
    if (index < xs.length - 1) {
      result.add(seperator);
    }
  });

  return result;
}

List<T> joinAll<T>(T seperator, List<List<T>> xss) {
  List<T> result = [];
  xss.asMap().forEach((index, x) {
    if (x.isEmpty) return;

    result.addAll(x);
    if (index < xss.length - 1) {
      result.add(seperator);
    }
  });

  return result;
}

final numberFormat = NumberFormat();

bool isNotNullOrEmpty(String? text) {
  return text != null && text.isNotEmpty;
}

/// Branch name chip (M3 `secondaryContainer` colors, monospace
/// code text).
class BranchChip extends StatelessWidget {
  final String? name;

  BranchChip(this.name);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 2, horizontal: 6),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Text(
        name!,
        style: textTheme.labelMedium?.copyWith(
          color: scheme.onSecondaryContainer,
          fontFamily: CommonStyle.monospace,
          height: 1,
        ),
      ),
    );
  }
}

launchUrl(String? url) async {
  if (url == null) return;

  final uri = Uri.tryParse(url);
  if (uri == null) return;

  if (await url_launcher.canLaunchUrl(uri)) {
    await url_launcher.launchUrl(uri);
  } else {
    // TODO: fallback
  }
}

/// Replacement for the discontinued `launch_review` package:
/// opens this app's store page (or the write-review page on iOS
/// when [iOSAppId] is given, matching the old default behaviour
/// of viewing the store listing).
Future<void> launchStoreReview({String? androidAppId, String? iOSAppId}) async {
  if (Platform.isIOS) {
    if (iOSAppId == null) return;
    await launchUrl('https://apps.apple.com/app/id$iOSAppId');
  } else if (Platform.isAndroid) {
    if (androidAppId == null) return;
    await launchUrl(
        'https://play.google.com/store/apps/details?id=$androidAppId');
  }
}

final dateFormat = DateFormat.yMMMMd();

int sortByKey<T>(T key, T a, T b) {
  if (a == key && b != key) return -1;
  if (a != key && b == key) return 1;
  return 0;
}

const TOTAL_COUNT_FALLBACK = 999; // TODO:

class ListPayload<T, K> {
  K cursor;
  bool hasMore;
  Iterable<T> items;

  ListPayload({
    required this.cursor,
    required this.hasMore,
    required this.items,
  });
}
