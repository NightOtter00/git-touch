import 'package:filesize/filesize.dart';
import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gl_project_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/entry_item.dart';
import 'package:git_touch/widgets/markdown_view.dart';
import 'package:git_touch/widgets/language_bar.dart';
import 'package:git_touch/widgets/repo_header.dart';
import 'package:git_touch/widgets/table_view.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/widgets/action_button.dart';

/// View for a GitLab project. Fetching (project, languages,
/// member count, README, branches) lives in
/// [GlProjectViewModel]; this widget only creates it (once, in
/// `initState`) and binds the payload. The former
/// `FutureBuilder`s for languages/member-count are gone: those
/// values now arrive resolved in the payload. The README
/// `Future<String>` is presented with the same
/// `MarkdownFlutterView`/`MarkdownWebView` split (chosen via
/// `theme.shouldUseMarkdownFlutterView`, as in `MarkdownView`)
/// that `MarkdownViewData` used to encapsulate.
class GlProjectScreen extends StatefulWidget {
  final int id;
  final String? branch;
  GlProjectScreen(this.id, {this.branch});

  @override
  _GlProjectScreenState createState() => _GlProjectScreenState();
}

class _GlProjectScreenState extends State<GlProjectScreen> {
  late final GlProjectViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GlProjectViewModel(
      context.read<AuthModel>(),
      context.read<ThemeModel>(),
      widget.id,
      branch: widget.branch,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final branch = widget.branch;
    return RefreshScaffold(
      title: AppBarTitle('Project'),
      viewModel: _viewModel,
      actionBuilder: (t, _) {
        return ActionButton(
          title: 'Project Actions',
          items: [
            ...ActionItem.getUrlActions(t.item1.webUrl),
          ],
        );
      },
      bodyBuilder: (t, _) {
        final p = t.item1;
        final languages = t.item2;
        final memberCount = t.item3;
        final readmeFuture = t.item4;
        final branches = t.item5;

        final theme = Provider.of<ThemeModel>(context);
        final prefix =
            '${_viewModel.auth.activeAccount!.domain}/${p.namespace!.path}/${p.name}'
                .urlencode;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            RepoHeader(
              avatarUrl: p.avatarUrl,
              avatarLink: p.namespace!.kind == 'group'
                  ? '/gitlab/group/${p.namespace!.id}'
                  : '/gitlab/user/${p.namespace!.id}',
              owner: p.namespace!.name,
              name: p.name,
              description: p.description,
              // trailings: <Widget>[
              //   if (badges.isNotEmpty)
              //     Wrap(spacing: 4, runSpacing: 4, children: [
              //       for (var label in badges)
              //         SvgPicture.network(label.renderedImageUrl, height: 20),
              //     ])
              // ],
            ),
            CommonStyle.border,
            Row(
              children: <Widget>[
                EntryItem(
                  count: memberCount,
                  text: 'Members',
                  url: '/gitlab/projects/$id/members',
                ),
                EntryItem(
                  count: p.starCount,
                  text: 'Stars',
                  url: '/gitlab/projects/$id/starrers',
                ),
                EntryItem(
                  count: p.forksCount,
                  text: 'Forks', // TODO:
                ),
              ],
            ),
            CommonStyle.border,
            LanguageBar([
              for (var e in languages.entries)
                LanguageBarItem(name: e.key, ratio: e.value / 100)
            ]),
            CommonStyle.border,
            TableView(
              items: [
                TableViewItem(
                  leftIconData: Octicons.code,
                  text: Text(languages.isEmpty
                      ? 'Code'
                      : languages.keys.first),
                  rightWidget: p.statistics == null
                      ? null
                      : Text(filesize(p.statistics!.repositorySize)),
                  url:
                      '/gitlab/projects/$id/tree/${branch == null ? p.defaultBranch : branch}',
                ),
                if (p.issuesEnabled!)
                  TableViewItem(
                    leftIconData: Octicons.issue_opened,
                    text: Text('Issues'),
                    rightWidget: Text(numberFormat.format(p.openIssuesCount)),
                    url: '/gitlab/projects/$id/issues?prefix=$prefix',
                  ),
                if (p.mergeRequestsEnabled!)
                  TableViewItem(
                    leftIconData: Octicons.git_pull_request,
                    text: Text('Merge Requests'),
                    url: '/gitlab/projects/$id/merge_requests?prefix=$prefix',
                  ),
                TableViewItem(
                  leftIconData: Octicons.history,
                  text: Text('Commits'),
                  rightWidget: p.statistics == null
                      ? null
                      : Text(p.statistics!.commitCount.toString()),
                  url:
                      '/gitlab/projects/$id/commits?prefix=$prefix&branch=${branch ?? p.defaultBranch}', // EDIT
                ),
                TableViewItem(
                  leftIconData: Octicons.git_branch,
                  text: Text('Branches'),
                  rightWidget: Text(
                      ((branch ?? p.defaultBranch) ?? '' /** empty project */) +
                          ' • ' +
                          branches.length.toString()),
                  onTap: () async {
                    if (branches.length < 2) return;

                    await theme.showPicker(
                      context,
                      PickerGroupItem(
                        value: branch,
                        items: branches
                            .map((b) => PickerItem(b.name, text: b.name))
                            .toList(),
                        onClose: (ref) {
                          if (ref != branch) {
                            theme.push(
                                context, '/gitlab/projects/$id?branch=$ref',
                                replace: true);
                          }
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
            CommonStyle.verticalGap,
            if (readmeFuture == null)
              Container()
            else if (theme.shouldUseMarkdownFlutterView)
              FutureBuilder<String>(
                future: readmeFuture,
                builder: (context, snapshot) {
                  if (snapshot.data == null) {
                    return Container();
                  } else {
                    return MarkdownFlutterView(snapshot.data);
                  }
                },
              )
            else
              FutureBuilder<String>(
                future: readmeFuture,
                builder: (context, snapshot) {
                  if (snapshot.data == null) {
                    return Container();
                  } else {
                    return MarkdownWebView(snapshot.data);
                  }
                },
              ),
          ],
        );
      },
    );
  }
}
