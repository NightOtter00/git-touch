import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gh_issue_view_model.dart';
import 'package:git_touch/widgets/action_button.dart';
import 'package:git_touch/widgets/avatar.dart';
import 'package:git_touch/widgets/label.dart';
import 'package:git_touch/widgets/link.dart';
import 'package:git_touch/widgets/timeline_item.dart';
import 'package:provider/provider.dart';
import '../scaffolds/long_list.dart';
import '../widgets/comment_item.dart';

/// View for an issue/pull-request long list. Fetching/paging and the
/// close/reopen mutation live in [GhIssueViewModel]; this widget
/// only creates it (once, in `initState`) and binds the header,
/// trailing actions and timeline item templates.
class GhIssueScreen extends StatefulWidget {
  final String owner;
  final String name;
  final int number;
  GhIssueScreen(this.owner, this.name, this.number);

  @override
  _GhIssueScreenState createState() => _GhIssueScreenState();
}

class _GhIssueScreenState extends State<GhIssueScreen> {
  late final GhIssueViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhIssueViewModel(
      context.read<AuthModel>(),
      widget.owner,
      widget.name,
      widget.number,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildHeader(
    BuildContext context, {
    required String? avatarUrl,
    required String title,
    required StateLabelStatus status,
    required Widget body,
    Iterable<Widget> extraWidgets = const [],
  }) {
    final owner = widget.owner;
    final name = widget.name;
    final number = widget.number;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: CommonStyle.padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LinkWidget(
                url: '/github/$owner/$name',
                child: Row(
                  children: <Widget>[
                    Avatar(url: avatarUrl, size: AvatarSize.extraSmall),
                    SizedBox(width: 4),
                    Text(
                      '$owner / $name',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '#$number',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              StateLabel(status, small: true),
              SizedBox(height: 8),
              CommonStyle.border,
              ...extraWidgets,
              SizedBox(height: 8),
              body,
            ],
          ),
        ),
        CommonStyle.border,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final owner = widget.owner;
    final name = widget.name;
    final number = widget.number;
    return LongListScaffold<GhIssueDetail, GhTimelineEvent>(
      title: Text('$owner/$name #$number'),
      viewModel: _viewModel,
      trailingBuilder: (detail) {
        return ActionButton(
          title: 'Actions',
          items: [
            if (!detail.isPullRequest && detail.viewerCanUpdate)
              ActionItem(
                text: detail.closed ? 'Reopen issue' : 'Close issue',
                onTap: (_) async {
                  await _viewModel.toggleIssueClosed(detail);
                },
              ),
            ...ActionItem.getUrlActions(detail.htmlUrl),
          ],
        );
      },
      headerBuilder: (detail) {
        return _buildHeader(
          context,
          avatarUrl: detail.author?.avatarUrl,
          title: detail.title,
          status: detail.isPullRequest
              ? detail.merged
                  ? StateLabelStatus.pullMerged
                  : detail.closed
                      ? StateLabelStatus.pullClosed
                      : StateLabelStatus.pullOpened
              : detail.closed
                  ? StateLabelStatus.issueClosed
                  : StateLabelStatus.issueOpened,
          body: CommentItem.rest(detail.asComment(),
              owner: owner, name: name),
          extraWidgets: detail.isPullRequest
              ? [
                  LinkWidget(
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text('${detail.changedFiles} files changed',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                          Row(
                            children: <Widget>[
                              Text('+${detail.additions}',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: GithubStateColors.open)),
                              SizedBox(width: 2),
                              Text('-${detail.deletions}',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.error)),
                              Icon(Ionicons.chevron_forward,
                                  color: Theme.of(context).colorScheme.outlineVariant),
                            ],
                          )
                        ],
                      ),
                    ),
                    url: '/github/$owner/$name/pull/$number/files',
                  ),
                  CommonStyle.border,
                ]
              : const [],
        );
      },
      itemBuilder: (e) => TimelineItem(e, owner: owner, name: name),
    );
  }
}
