
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/widgets/action_button.dart';
import 'package:git_touch/widgets/markdown_view.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../utils/utils.dart';
import 'avatar.dart';
import 'link.dart';
import 'user_name.dart';

class EmojiPayload {
  String key;
  String text;
  int count;
  bool reacted;
  EmojiPayload({
    required this.key,
    required this.text,
    required this.count,
    required this.reacted,
  });
}

typedef EmojiUpdateCallaback = void Function(String content);

class GhEmojiAction extends StatefulWidget {
  final String owner;
  final String name;
  final int? commentId;
  final int? issueNumber;
  final bool isReviewComment;
  final Iterable<EmojiPayload> items;
  final EmojiUpdateCallaback onReaction;

  GhEmojiAction({
    required this.owner,
    required this.name,
    this.commentId,
    this.issueNumber,
    this.isReviewComment = false,
    required Map<String, int> reactions,
    required this.onReaction,
  }) : items = [
          EmojiPayload(
            key: '+1',
            text: '👍',
            count: reactions['+1'] ?? 0,
            // REST reactions summary does not expose viewerHasReacted.
            reacted: false,
          ),
          EmojiPayload(
            key: '-1',
            text: '👎',
            count: reactions['-1'] ?? 0,
            reacted: false,
          ),
          EmojiPayload(
            key: 'laugh',
            text: '😄',
            count: reactions['laugh'] ?? 0,
            reacted: false,
          ),
          EmojiPayload(
            key: 'hooray',
            text: '🎉',
            count: reactions['hooray'] ?? 0,
            reacted: false,
          ),
          EmojiPayload(
            key: 'confused',
            text: '😕',
            count: reactions['confused'] ?? 0,
            reacted: false,
          ),
          EmojiPayload(
            key: 'heart',
            text: '❤️',
            count: reactions['heart'] ?? 0,
            reacted: false,
          ),
          EmojiPayload(
            key: 'rocket',
            text: '🚀',
            count: reactions['rocket'] ?? 0,
            reacted: false,
          ),
          EmojiPayload(
            key: 'eyes',
            text: '👀',
            count: reactions['eyes'] ?? 0,
            reacted: false,
          ),
        ];
  @override
  _GhEmojiActionState createState() => _GhEmojiActionState();
}

class _GhEmojiActionState extends State<GhEmojiAction> {
  _onReaction(EmojiPayload item) async {
    final o = widget.owner;
    final n = widget.name;
    final path = widget.commentId != null
        ? (widget.isReviewComment
            ? '/repos/$o/$n/pulls/comments/${widget.commentId}/reactions'
            : '/repos/$o/$n/issues/comments/${widget.commentId}/reactions')
        : '/repos/$o/$n/issues/${widget.issueNumber}/reactions';
    try {
      final auth = context.read<AuthModel>();
      if (!item.reacted) {
        await auth.githubApi('POST', path, body: {'content': item.key});
      } else {
        await auth.githubApi(
            'DELETE', '$path/${Uri.encodeComponent(item.key)}');
      }
      if (!mounted) return;
      setState(() {
        item.reacted = !item.reacted;
        if (item.reacted) {
          item.count++;
        } else {
          item.count--;
        }
      });
    } catch (_) {
      // Ignore errors: githubApi does not throw on HTTP error status,
      // only on network failure.
    }
    // TODO: should set state from parent widgets
    // widget.onReaction(item.key);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeModel>(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final item in widget.items)
          if (item.count > 0)
            LinkWidget(
              onTap: () {
                _onReaction(item);
              },
              child: Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: item.reacted
                      ? Theme.of(context).colorScheme.secondaryContainer
                      : Colors.transparent,
                ),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(item.text, style: Theme.of(context).textTheme.titleMedium),
                    SizedBox(width: 4),
                    Text(numberFormat.format(item.count),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary))
                  ],
                ),
              ),
            ),
        LinkWidget(
          onTap: () async {
            await theme.showActions(context, [
              for (final item in widget.items)
                ActionItem(
                  text: item.text,
                  onTap: (_) {
                    _onReaction(item);
                  },
                )
            ]);
          },
          child: Container(
            padding: EdgeInsets.all(4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text('+', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
                Icon(Octicons.smiley, color: Theme.of(context).colorScheme.primary, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CommentItem extends StatelessWidget {
  final Avatar avatar;
  final String? login;
  final DateTime? createdAt;
  final String? body;
  final String prefix;
  final List<Widget>? widgets;
  final List<ActionItem>? commentActionItemList;

  CommentItem.rest(GhComment c, {required String owner, required String name})
      : avatar = Avatar(
          url: c.author?.avatarUrl ??
              'https://avatars.githubusercontent.com/u/10137?s=460&u=b1951d34a583cf12ec0d3b0781ba19be97726318&v=4',
          linkUrl: '/github/' + (c.author?.login ?? 'ghost'),
        ),
        login = c.author?.login ?? 'ghost',
        createdAt = c.createdAt,
        body = c.body,
        widgets = (c.id != null || c.issueNumber != null)
            ? [
                GhEmojiAction(
                  owner: owner,
                  name: name,
                  commentId: c.id,
                  issueNumber: c.issueNumber,
                  isReviewComment: c.isReviewComment,
                  reactions: c.reactions,
                  onReaction: (key) {},
                )
              ]
            : <Widget>[],
        prefix = 'github',
        commentActionItemList = []; // TODO

  CommentItem({
    required this.avatar,
    required this.login,
    required this.createdAt,
    required this.body,
    required this.prefix,
    this.widgets,
    this.commentActionItemList,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(children: <Widget>[
          avatar,
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                UserName(login, prefix),
                SizedBox(height: 2),
                Text(
                  timeago.format(createdAt!),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Align(
              alignment: Alignment.centerRight,
              child: ActionButton(
                iconData: Octicons.kebab_horizontal,
                title: 'Comment Actions',
                items: [
                  if (commentActionItemList != null) ...commentActionItemList!
                ],
              )),
        ]),
        SizedBox(height: 12),
        MarkdownFlutterView(body, padding: EdgeInsets.zero), // TODO: link
        SizedBox(height: 12),
        if (widgets != null) ...widgets!
      ],
    );
  }
}
