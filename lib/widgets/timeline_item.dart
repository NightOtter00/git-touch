import 'dart:core';
import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/widgets/label.dart';
import '../utils/utils.dart';
import 'comment_item.dart';

TextSpan createUserSpan(BuildContext context, String? login) {
  return createLinkSpan(context, login, '/github/$login');
}

class TimelineEventItem extends StatelessWidget {
  final String? actor;
  final IconData iconData;
  final Color? iconColor;
  final TextSpan? textSpan;

  TimelineEventItem({
    this.actor,
    this.iconData = Octicons.smiley,
    this.iconColor,
    this.textSpan,
  });

  @override
  Widget build(BuildContext context) {

    return Row(
      children: <Widget>[
        SizedBox(width: 6),
        Icon(iconData,
            color: iconColor ??
                Theme.of(context).colorScheme.onSurfaceVariant,
            size: 20),
        SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurface),
              children: [
                // TODO: actor is null
                createUserSpan(context, actor),
                textSpan!,
                // TextSpan(text: ' ' + TimeAgo.formatFromString(item['createdAt']))
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TimelineItem extends StatelessWidget {
  final GhTimelineEvent event;
  final String owner;
  final String name;
  TimelineItem(this.event, {required this.owner, required this.name});

  String _shortId(String? value, int length) {
    if (value == null) return '';
    return value.length > length ? value.substring(0, length) : value;
  }

  Widget _buildFallback(String? type) {
    return TimelineEventItem(
      actor: '',
      iconData: Octicons.smiley,
      textSpan: TextSpan(children: [
        TextSpan(text: 'Woops, $type type not implemented yet'),
      ]),
    );
  }

  Widget _buildByType(BuildContext context, String? type) {
    final actor = event.actor?.login ?? '';

    switch (type) {
      // common types
      case 'committed':
        final commitId = event.commitId;
        if (commitId == null) {
          return _buildFallback(type);
        }
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.git_commit,
          textSpan: TextSpan(children: [
            TextSpan(text: ' added commit '),
            TextSpan(text: _shortId(commitId, 8)),
          ]),
        );
      case 'commented':
        return CommentItem.rest(GhComment.fromTimelineEvent(event),
            owner: owner, name: name);
      case 'cross-referenced':
        final sourceNumber = event.sourceNumber;
        if (sourceNumber == null) {
          return _buildFallback(type);
        }
        final sourceOwner = event.sourceOwner ?? '';
        final sourceName = event.sourceName ?? '';
        final prefix = event.sourceIsPullRequest ? 'pull' : 'issues';
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.dot_fill,
          iconColor: GithubStateColors.open,
          textSpan: TextSpan(children: [
            TextSpan(text: ' referenced this on '),
            createLinkSpan(context, '$sourceOwner/$sourceName#$sourceNumber',
                '/github/$sourceOwner/$sourceName/$prefix/$sourceNumber'),
          ]),
        );
      case 'closed':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.circle_slash,
          iconColor: GithubStateColors.closed,
          textSpan: TextSpan(text: ' closed this '),
        );

      case 'reopened':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.dot_fill,
          iconColor: GithubStateColors.open,
          textSpan: TextSpan(text: ' reopened this '),
        );
      case 'subscribed':
        return TimelineEventItem(
          actor: actor,
          textSpan: TextSpan(text: ' subscribed to this issue '),
        );
      case 'unsubscribed':
        return TimelineEventItem(
          actor: actor,
          textSpan: TextSpan(text: ' unsubscribed from this issue '),
        );
      case 'referenced':
        if (event.commitId == null) {
          return Container();
        }
        if (event.isCrossRepository) {
          return TimelineEventItem(
            actor: actor,
            iconData: Octicons.bookmark,
            textSpan: TextSpan(children: [
              TextSpan(text: ' referenced this pull request from commit '),
              TextSpan(text: _shortId(event.commitId, 8)),
              TextSpan(text: ' from ' + (event.commitRepositoryName ?? '')),
            ]),
          );
        }
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.bookmark,
          textSpan: TextSpan(children: [
            TextSpan(text: ' referenced this pull request from commit '),
            TextSpan(text: _shortId(event.commitId, 8)),
          ]),
        );
      case 'assigned':
        final assignee = event.assignee?.login;
        if (assignee == null) {
          return _buildFallback(type);
        }
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.key,
          textSpan: TextSpan(children: [
            TextSpan(text: ' assigned this to '),
            createLinkSpan(context, assignee, '/github/$assignee'),
          ]),
        );
      case 'unassigned':
        final assignee = event.assignee?.login;
        if (assignee == null) {
          return _buildFallback(type);
        }
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.key,
          textSpan: TextSpan(children: [
            TextSpan(text: ' unassigned this from '),
            createLinkSpan(context, assignee, '/github/$assignee')
          ]),
        );
      case 'labeled':
        final label = event.label;
        if (label == null) {
          return _buildFallback(type);
        }
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.tag,
          textSpan: TextSpan(children: [
            TextSpan(text: ' added '),
            WidgetSpan(
                child: MyLabel(name: label.name, cssColor: label.color)),
            TextSpan(text: ' label'),
          ]),
        );
      case 'unlabeled':
        final label = event.label;
        if (label == null) {
          return _buildFallback(type);
        }
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.tag,
          textSpan: TextSpan(children: [
            TextSpan(text: ' removed '),
            WidgetSpan(
                child: MyLabel(name: label.name, cssColor: label.color)),
            TextSpan(text: ' label'),
          ]),
        );
      case 'milestoned':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.milestone,
          textSpan: TextSpan(children: [
            TextSpan(text: ' added this to '),
            TextSpan(text: event.milestoneTitle ?? ''),
            TextSpan(text: ' milestone'),
          ]),
        );
      case 'demilestoned':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.milestone,
          textSpan: TextSpan(children: [
            TextSpan(text: ' removed this from '),
            TextSpan(text: event.milestoneTitle ?? ''),
            TextSpan(text: ' milestone'),
          ]),
        );
      case 'renamed':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.pencil,
          textSpan: TextSpan(children: [
            TextSpan(text: ' changed the title '),
            TextSpan(
              text: event.renameFrom ?? '',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(decoration: TextDecoration.lineThrough),
            ),
            TextSpan(text: ' to '),
            TextSpan(text: event.renameTo ?? '')
          ]),
        );
      case 'locked':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.lock,
          textSpan: TextSpan(children: [
            TextSpan(text: ' locked this conversation '),
          ]),
        );
      case 'unlocked':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.key,
          textSpan: TextSpan(children: [
            TextSpan(text: ' unlocked this conversation '),
          ]),
        );

      // pull request only types
      case 'merged':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.git_merge,
          iconColor: GithubStateColors.merged,
          textSpan: TextSpan(children: [
            TextSpan(text: ' merged commit '),
            TextSpan(text: _shortId(event.commitId, 8)),
            if (event.baseRefName != null)
              TextSpan(text: ' into ${event.baseRefName}'),
          ]),
        );
      case 'mentioned':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.bookmark,
          textSpan: TextSpan(text: ' was mentioned '),
        );
      case 'pinned':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.pin,
          textSpan: TextSpan(text: ' pinned this issue '),
        );
      case 'deployed':
        return TimelineEventItem(
          actor: actor,
          textSpan: TextSpan(children: [
            TextSpan(text: ' deployed the pull request '),
            if (event.headRefName != null)
              TextSpan(text: event.headRefName),
          ]),
        );
      case 'deployment_environment_changed':
        return TimelineEventItem(
          actor: actor,
          textSpan: TextSpan(
              text: ' changed the deployment environment to ' +
                  (event.deploymentEnvironment ?? '')),
        );
      case 'head_ref_deleted':
        return TimelineEventItem(
          actor: actor,
          iconData: Octicons.git_branch,
          textSpan: TextSpan(children: [
            TextSpan(text: ' deleted the '),
            TextSpan(text: event.headRefName ?? ''),
            TextSpan(text: ' branch'),
          ]),
        );
      case 'head_ref_restored':
        return TimelineEventItem(
          actor: actor,
          textSpan: TextSpan(children: [
            TextSpan(text: ' restored the '),
            WidgetSpan(child: BranchChip(event.headRefName ?? '')),
            TextSpan(text: ' branch')
          ]),
        );
      case 'head_ref_force_pushed':
        return TimelineEventItem(
          iconData: Octicons.repo_push,
          actor: actor,
          textSpan: TextSpan(
            children: [
              TextSpan(text: ' force-pushed the '),
              WidgetSpan(child: BranchChip(event.headRefName ?? '')),
              TextSpan(text: ' branch from '),
              TextSpan(
                text: _shortId(event.beforeSha, 7),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
              TextSpan(text: ' to '),
              TextSpan(
                text: _shortId(event.afterSha, 7),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ),
        );
      case 'base_ref_force_pushed':
        return TimelineEventItem(
          iconData: Octicons.repo_push,
          actor: actor,
          textSpan: TextSpan(
            children: [
              TextSpan(text: ' force-pushed the '),
              WidgetSpan(child: BranchChip(event.baseRefName ?? '')),
              TextSpan(text: ' branch from '),
              TextSpan(
                text: _shortId(event.beforeSha, 7),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
              TextSpan(text: ' to '),
              TextSpan(
                text: _shortId(event.afterSha, 7),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ),
        );
      case 'review_requested':
        final requestedReviewer = event.requestedReviewerLogin;
        if (requestedReviewer == null) {
          return _buildFallback(type);
        }
        return TimelineEventItem(
          iconData: Octicons.eye,
          actor: actor,
          textSpan: TextSpan(children: [
            TextSpan(text: ' requested a review from '),
            createUserSpan(context, requestedReviewer),
          ]),
        );
      case 'review_request_removed':
        final requestedReviewer = event.requestedReviewerLogin;
        if (requestedReviewer == null) {
          return _buildFallback(type);
        }
        return TimelineEventItem(
          iconData: Octicons.eye,
          actor: actor,
          textSpan: TextSpan(children: [
            TextSpan(text: ' removed '),
            createUserSpan(context, requestedReviewer),
            TextSpan(text: ' from the review request '),
          ]),
        );
      case 'review_dismissed':
        return TimelineEventItem(
          iconData: Octicons.eye,
          actor: actor,
          textSpan: TextSpan(children: [
            TextSpan(
                text:
                    ' dismissed the pull request review requested by '),
            if (event.reviewRequestedByLogin != null)
              createUserSpan(context, event.reviewRequestedByLogin),
          ]),
        );
      default:
        return _buildFallback(type);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: CommonStyle.padding,
      child: _buildByType(context, event.event),
    );
  }
}
