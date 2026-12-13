import 'package:filesize/filesize.dart';
import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gh_repo_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/entry_item.dart';
import 'package:git_touch/widgets/markdown_view.dart';
import 'package:git_touch/widgets/label.dart';
import 'package:git_touch/widgets/language_bar.dart';
import 'package:git_touch/widgets/mutation_button.dart';
import 'package:git_touch/widgets/repo_header.dart';
import 'package:git_touch/widgets/table_view.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/models/theme.dart';
import 'package:tuple/tuple.dart';
import 'package:git_touch/widgets/action_button.dart';

/// View for a repository. Fetching and the star/watch mutations live
/// in [GhRepoViewModel]; this widget only creates it (once, in
/// `initState`), shows the watch-state action sheet, and binds the
/// payload to the header/table/README templates.
class GhRepoScreen extends StatefulWidget {
  final String owner;
  final String name;
  final String? branch;
  GhRepoScreen(this.owner, this.name, {this.branch});

  @override
  _GhRepoScreenState createState() => _GhRepoScreenState();
}

class _GhRepoScreenState extends State<GhRepoScreen> {
  late final GhRepoViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhRepoViewModel(
      context.read<AuthModel>(),
      context.read<ThemeModel>(),
      widget.owner,
      widget.name,
      widget.branch,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  String _buildWatchState(GhSubscriptionState? state) {
    switch (state) {
      case GhSubscriptionState.ignored:
        return 'Ignoring';
      case GhSubscriptionState.subscribed:
        return 'Watching';
      case GhSubscriptionState.unsubscribed:
        return 'Not watching';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeModel>(context);
    final owner = widget.owner;
    final name = widget.name;
    final branch = widget.branch;
    return RefreshScaffold<
        Tuple3<GhRepoDetail, Future<int>, MarkdownViewData>>(
      title: AppBarTitle('Repository'),
      viewModel: _viewModel,
      actionBuilder: (data, _) {
        final repo = data.item1;
        return ActionButton(
          title: 'Repository Actions',
          items: [
            ActionItem(
              text: 'Projects(${repo.projectsCount})',
              url: '${repo.htmlUrl}/projects',
            ),
            ...ActionItem.getUrlActions(repo.htmlUrl),
          ],
        );
      },
      bodyBuilder: (data, _) {
        final repo = data.item1;
        final contributionFuture = data.item2;
        final readmeData = data.item3;

        final refName = repo.refName;
        final license = repo.licenseSpdxId ?? repo.licenseName;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            RepoHeader(
              avatarUrl: repo.owner.avatarUrl,
              avatarLink: '/github/${repo.owner.login}',
              name: repo.name,
              owner: repo.owner.login,
              description: repo.description,
              homepageUrl: repo.homepageUrl,
              actions: [
                Row(
                  children: <Widget>[
                    MutationButton(
                      active: repo.viewerSubscription ==
                          GhSubscriptionState.subscribed,
                      text: _buildWatchState(repo.viewerSubscription),
                      onTap: () async {
                        theme.showActions(context, [
                          for (var v in GhSubscriptionState.values)
                            ActionItem(
                              text: _buildWatchState(v),
                              onTap: (_) async {
                                await _viewModel.setWatchState(v);
                              },
                            )
                        ]);
                      },
                    ),
                    SizedBox(width: 8),
                    MutationButton(
                      active: repo.viewerHasStarred,
                      text: repo.viewerHasStarred ? 'Unstar' : 'Star',
                      onTap: () async {
                        await _viewModel.toggleStar();
                      },
                    ),
                  ],
                ),
              ],
              trailings: <Widget>[
                if (repo.topics.isNotEmpty)
                  // TODO: link
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: repo.topics
                        .map((name) => MyLabel(
                              name: name,
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              textColor: Theme.of(context).colorScheme.primary,
                            ))
                        .toList(),
                  )
              ],
            ),
            CommonStyle.border,
            Row(
              children: <Widget>[
                EntryItem(
                  count: repo.watchersCount,
                  text: 'Watchers',
                  url: '/github/$owner/$name/watchers',
                ),
                EntryItem(
                  count: repo.stargazersCount,
                  text: 'Stars',
                  url: '/github/$owner/$name/stargazers',
                ),
                EntryItem(
                  count: repo.forksCount,
                  text: 'Forks',
                  url: 'https://github.com/$owner/$name/network/members',
                ),
              ],
            ),
            if (repo.languages.isNotEmpty) ...[
              CommonStyle.border,
              LanguageBar([
                for (var e in repo.languages)
                  LanguageBarItem(
                    name: e.name,
                    ratio: e.size / repo.languagesTotal,
                    hexColor: e.color,
                  )
              ]),
            ],
            TableView(
              items: [
                TableViewItem(
                  leftIconData: Octicons.code,
                  text: Text(repo.primaryLanguage ?? 'Code'),
                  rightWidget: Text(
                    (license == null ? '' : '$license • ') +
                        filesize(repo.sizeKb * 1000),
                  ),
                  url: '/github/$owner/$name/blob/$refName',
                ),
                if (repo.hasIssuesEnabled)
                  TableViewItem(
                    leftIconData: Octicons.issue_opened,
                    text: Text('Issues'),
                    rightWidget:
                        Text(numberFormat.format(repo.issuesCount)),
                    url: '/github/$owner/$name/issues',
                  ),
                TableViewItem(
                  leftIconData: Octicons.git_pull_request,
                  text: Text('Pull requests'),
                  rightWidget:
                      Text(numberFormat.format(repo.pullRequestsCount)),
                  url: '/github/$owner/$name/pulls',
                ),
                TableViewItem(
                  leftIconData: Octicons.history,
                  text: Text('Commits'),
                  rightWidget: Text(repo.commitsCount.toString()),
                  url: '/github/$owner/$name/commits/$refName',
                ),
                TableViewItem(
                  leftIconData: Octicons.git_branch,
                  text: Text('Branches'),
                  rightWidget: Text('$refName • ' +
                      numberFormat.format(repo.refsCount)),
                  onTap: () async {
                    final refs = repo.branchNames;
                    if (refs.length < 2) return;

                    await theme.showPicker(
                      context,
                      PickerGroupItem(
                        value: refName,
                        items: refs
                            .map((b) => PickerItem(b, text: b))
                            .toList(),
                        onClose: (ref) {
                          if (ref != branch) {
                            theme.push(
                                context, '/github/$owner/$name?ref=$ref',
                                replace: true);
                          }
                        },
                      ),
                    );
                  },
                ),
                TableViewItem(
                  leftIconData: Octicons.organization,
                  text: Text('Contributors'),
                  rightWidget: FutureBuilder<int>(
                    future: contributionFuture,
                    builder: (context, snapshot) {
                      return Text(snapshot.data?.toString() ?? '');
                    },
                  ),
                  url: '/github/$owner/$name/contributors',
                ),
                TableViewItem(
                  leftIconData: Octicons.book,
                  text: Text("Releases"),
                  url: '/github/$owner/$name/releases',
                  rightWidget: Text(repo.releasesCount.toString()),
                ),
              ],
            ),
            MarkdownView(readmeData),
          ],
        );
      },
    );
  }
}
