import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/scaffolds/refresh_stateful.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gh_user_view_model.dart';
import 'package:git_touch/widgets/action_entry.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/mutation_button.dart';
import 'package:git_touch/widgets/entry_item.dart';
import 'package:git_touch/widgets/repository_item.dart';
import 'package:git_touch/widgets/table_view.dart';
import 'package:git_touch/widgets/text_with_at.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/widgets/user_header.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/widgets/action_button.dart';

class _Repos extends StatelessWidget {
  final Iterable<GhRepoItem> repos;

  _Repos(this.repos);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TableViewHeader('popular repositories'),
        ...join(
          CommonStyle.border,
          repos.map((v) {
            return RepositoryItem.gh(
              owner: v.owner.login,
              avatarUrl: v.owner.avatarUrl,
              name: v.name,
              description: v.description,
              starCount: v.starCount,
              forkCount: v.forkCount,
              primaryLanguageName: v.languageName,
              primaryLanguageColor: v.languageColor,
              isPrivate: v.isPrivate,
              isFork: v.isFork,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _User extends StatelessWidget {
  final GhUserProfile? p;
  final bool isViewer;
  final List<Widget> rightWidgets;
  const _User(this.p, {this.isViewer = false, this.rightWidgets = const []});

  @override
  Widget build(BuildContext context) {
    final login = p!.login;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        UserHeader(
          avatarUrl: p!.avatarUrl,
          name: p!.name,
          login: p!.login,
          createdAt: p!.createdAt,
          bio: p!.bio,
          isViewer: isViewer,
          rightWidgets: rightWidgets,
        ),
        CommonStyle.border,
        Row(children: [
          EntryItem(
            count: p!.publicRepos,
            text: 'Repositories',
            url: '/github/$login?tab=repositories',
          ),
          EntryItem(
            count: p!.starredCount,
            text: 'Stars',
            url: '/github/$login?tab=stars',
          ),
          EntryItem(
            count: p!.followers,
            text: 'Followers',
            url: '/github/$login?tab=followers',
          ),
          EntryItem(
            count: p!.following,
            text: 'Following',
            url: '/github/$login?tab=following',
          ),
        ]),
        CommonStyle.border,
        TableView(
          items: [
            if (isViewer) ...[
              TableViewItem(
                leftIconData: Ionicons.cog,
                text: Text('Settings'),
                url: '/settings',
              ),
              TableViewItem(
                leftIconData: Ionicons.information_circle_outline,
                text: Text('About'),
                url: '/about',
              ),
            ],
            TableViewItem(
              leftIconData: Octicons.rss,
              text: Text('Events'),
              url: '/github/$login?tab=events',
            ),
            TableViewItem(
              leftIconData: Octicons.book,
              text: Text('Gists'),
              url: '/github/$login?tab=gists',
            ),
            TableViewItem(
              leftIconData: Octicons.home,
              text: Text('Organizations'),
              url: '/github/$login?tab=organizations',
            ),
            if (isNotNullOrEmpty(p!.company))
              TableViewItem(
                leftIconData: Octicons.organization,
                text: TextWithAt(
                  text: p!.company!,
                  linkFactory: (text) => '/github/' + text.substring(1),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                  oneLine: true,
                ),
              ),
            if (isNotNullOrEmpty(p!.location))
              TableViewItem(
                leftIconData: Octicons.location,
                text: Text(p!.location!),
                onTap: () {
                  launchUrl('https://www.google.com/maps/place/' +
                      p!.location!.replaceAll(RegExp(r'\s+'), ''));
                },
              ),
            if (isNotNullOrEmpty(p!.email))
              TableViewItem(
                leftIconData: Octicons.mail,
                text: Text(p!.email!),
                onTap: () {
                  launchUrl('mailto:' + p!.email!);
                },
              ),
            if (isNotNullOrEmpty(p!.websiteUrl))
              TableViewItem(
                leftIconData: Octicons.link,
                text: Text(p!.websiteUrl!),
                onTap: () {
                  var url = p!.websiteUrl!;
                  if (!url.startsWith('http')) {
                    url = 'http://$url';
                  }
                  launchUrl(url);
                },
              ),
          ],
        ),
        CommonStyle.verticalGap,
        _Repos(p!.displayRepos),
        CommonStyle.verticalGap,
      ],
    );
  }
}

class _Org extends StatelessWidget {
  final GhUserProfile? p;
  _Org(this.p);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        UserHeader(
          avatarUrl: p!.avatarUrl,
          name: p!.name,
          login: p!.login,
          createdAt: p!.createdAt,
          bio: p!.bio,
        ),
        CommonStyle.border,
        Row(children: [
          EntryItem(
            count: p!.publicRepos,
            text: 'Repositories',
            url: '/github/${p!.login}?tab=orgrepo',
          ),
          EntryItem(
            count: p!.publicMembers,
            text: 'Members',
            url: '/github/${p!.login}?tab=people',
          ),
        ]),
        TableView(
          items: [
            TableViewItem(
              leftIconData: Octicons.rss,
              text: Text('Events'),
              url: '/github/${p!.login}?tab=events',
            ),
            if (isNotNullOrEmpty(p!.location))
              TableViewItem(
                leftIconData: Octicons.location,
                text: Text(p!.location!),
                onTap: () {
                  launchUrl('https://www.google.com/maps/place/' +
                      p!.location!.replaceAll(RegExp(r'\s+'), ''));
                },
              ),
            if (isNotNullOrEmpty(p!.email))
              TableViewItem(
                leftIconData: Octicons.mail,
                text: Text(p!.email!),
                onTap: () {
                  launchUrl('mailto:' + p!.email!);
                },
              ),
            if (isNotNullOrEmpty(p!.websiteUrl))
              TableViewItem(
                leftIconData: Octicons.link,
                text: Text(p!.websiteUrl!),
                onTap: () {
                  var url = p!.websiteUrl!;
                  if (!url.startsWith('http')) {
                    url = 'http://$url';
                  }
                  launchUrl(url);
                },
              ),
          ],
        ),
        CommonStyle.verticalGap,
        _Repos(p!.displayRepos),
        CommonStyle.verticalGap,
      ],
    );
  }
}

/// View for the "me" profile. Fetching lives in
/// [GhViewerViewModel]; this widget only creates it (once, in
/// `initState`) and binds the payload to [_User].
class GhViewer extends StatefulWidget {
  @override
  _GhViewerState createState() => _GhViewerState();
}

class _GhViewerState extends State<GhViewer> {
  late final GhViewerViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhViewerViewModel(context.read<AuthModel>());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshScaffold<GhUserProfile?>(
      viewModel: _viewModel,
      title: AppBarTitle('Me'),
      action: ActionEntry(
        iconData: Ionicons.cog,
        url: '/settings',
      ),
      bodyBuilder: (p, _) {
        return _User(p, isViewer: true);
      },
    );
  }
}

/// View for a user/organization profile. Fetching and the
/// follow/unfollow mutation live in [GhUserViewModel]; this widget
/// only creates it (once, in `initState`) and binds the payload.
class GhUser extends StatefulWidget {
  final String login;
  GhUser(this.login);

  @override
  _GhUserState createState() => _GhUserState();
}

class _GhUserState extends State<GhUser> {
  late final GhUserViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhUserViewModel(
      context.read<AuthModel>(),
      widget.login,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshScaffold<GhUserProfile?>(
      viewModel: _viewModel,
      title: AppBarTitle(widget.login),
      actionBuilder: (payload, _) {
        return ActionButton(
          title: 'User Actions',
          items: ActionItem.getUrlActions(payload!.htmlUrl),
        );
      },
      bodyBuilder: (data, _) {
        if (data!.isOrganization) {
          return _Org(data);
        } else {
          return _User(
            data,
            rightWidgets: [
              if (data.viewerCanFollow)
                MutationButton(
                  active: data.viewerIsFollowing,
                  text: data.viewerIsFollowing
                      ? 'Unfollow'
                      : 'Follow',
                  onTap: () async {
                    await _viewModel.toggleFollow();
                  },
                )
            ],
          );
        }
      },
    );
  }
}
