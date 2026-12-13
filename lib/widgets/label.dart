import 'package:material_ui/material_ui.dart';
import 'package:git_touch/utils/utils.dart';

enum StateLabelStatus {
  issueOpened,
  issueClosed,
  pullOpened,
  pullClosed,
  pullMerged,
}

/// GitHub state pill (Open/Closed/Merged) with icon + text.
/// Colors are GitHub's semantic state colors
/// (`GithubStateColors`), text uses the M3 label typography.
class StateLabel extends StatelessWidget {
  final StateLabelStatus status;
  final bool small;

  StateLabel(this.status, {this.small = false});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final Color bg;
    final IconData icon;
    final String label;
    switch (status) {
      case StateLabelStatus.issueOpened:
        bg = GithubStateColors.open;
        icon = Octicons.issue_opened;
        label = 'Open';
        break;
      case StateLabelStatus.issueClosed:
        bg = GithubStateColors.closed;
        icon = Octicons.issue_closed;
        label = 'Closed';
        break;
      case StateLabelStatus.pullOpened:
        bg = GithubStateColors.open;
        icon = Octicons.git_pull_request;
        label = 'Open';
        break;
      case StateLabelStatus.pullClosed:
        bg = GithubStateColors.closed;
        icon = Octicons.git_pull_request;
        label = 'Closed';
        break;
      case StateLabelStatus.pullMerged:
        bg = GithubStateColors.merged;
        icon = Octicons.git_merge;
        label = 'Merged';
        break;
    }

    final textStyle = (small ? textTheme.labelSmall : textTheme.labelMedium)
        ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600);

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: small ? 2 : 4,
        horizontal: small ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: small ? 12 : 14, color: Colors.white),
          SizedBox(width: 4),
          Text(label, style: textStyle),
        ],
      ),
    );
  }
}

/// GitHub label chip. The background is the label's own color from
/// GitHub (data, not theme); text uses the M3 label typography with
/// a contrast color derived from that background.
class MyLabel extends StatelessWidget {
  final String? name;
  final Color? color;
  final String? cssColor;
  final Color? textColor;

  MyLabel({
    required this.name,
    this.color,
    this.cssColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final _color = color ?? convertColor(cssColor);
    return Container(
      padding: EdgeInsets.symmetric(vertical: 2, horizontal: 8),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Text(
        name!,
        style: textTheme.labelSmall?.copyWith(
          color: textColor ?? getFontColorByBrightness(_color),
        ),
      ),
    );
  }
}
