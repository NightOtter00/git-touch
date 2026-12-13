import 'package:material_ui/material_ui.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gl_issue_view_model.dart';
import 'package:git_touch/widgets/avatar.dart';
import 'package:git_touch/widgets/comment_item.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/models/auth.dart';

/// View for a GitLab issue/merge-request. Fetching lives in
/// [GlIssueViewModel]; this widget only creates it (once, in
/// `initState`) and binds the payload.
class GlIssueScreen extends StatefulWidget {
  final int projectId;
  final int iid;
  final bool isMr;

  GlIssueScreen(this.projectId, this.iid, {this.isMr = false});

  @override
  _GlIssueScreenState createState() => _GlIssueScreenState();
}

class _GlIssueScreenState extends State<GlIssueScreen> {
  late final GlIssueViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlIssueViewModel(
      context.read<AuthModel>(),
      widget.projectId,
      widget.iid,
      isMr: widget.isMr,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshScaffold(
      title: Text('Issue' + '#${widget.iid}'),
      viewModel: _viewModel,
      bodyBuilder: (data, _) {
        final issue = data.item1;
        final notes = data.item2;
        // final emoji = data.item3;

        return Column(
          children: <Widget>[
            Container(
              padding: CommonStyle.padding,
              child: CommentItem(
                avatar: Avatar(
                  url: issue.author!.avatarUrl,
                  linkUrl: '/gitlab/user/${issue.author!.id}',
                ),
                createdAt: issue.createdAt,
                body: issue.description,
                login: issue.author!.username,
                prefix: 'gitlab',
              ),
            ),
            CommonStyle.border,
            Column(
              children: <Widget>[
                for (var note in notes)
                  if (note.system!)
                    Container(
                      padding: CommonStyle.padding,
                      child: Text.rich(
                        TextSpan(children: [
                          WidgetSpan(
                              child: Avatar(url: note.author!.avatarUrl)),
                          TextSpan(text: note.author!.name),
                          TextSpan(text: note.body),
                        ]),
                      ),
                    )
                  else
                    Container(
                      padding: CommonStyle.padding,
                      child: CommentItem(
                        avatar: Avatar(
                          url: note.author!.avatarUrl,
                          linkUrl: '/gitlab/user/${note.author!.id}',
                        ),
                        createdAt: note.createdAt,
                        body: note.body,
                        login: note.author!.username,
                        prefix: 'gitlab',
                      ),
                    )
              ],
            )
          ],
        );
      },
    );
  }
}
