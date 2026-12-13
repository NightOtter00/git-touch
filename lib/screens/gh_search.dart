import 'package:material_ui/material_ui.dart';

import 'package:git_touch/scaffolds/common.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gh_search_view_model.dart';
import 'package:git_touch/models/github_rest.dart';
import 'package:git_touch/widgets/issue_item.dart';
import 'package:git_touch/widgets/loading.dart';
import 'package:git_touch/widgets/user_item.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/widgets/repository_item.dart';
import 'package:timeago/timeago.dart' as timeago;

/// View for the search screen. Query state, results and the
/// search itself live in [GhSearchViewModel]; this widget keeps
/// only the `TextEditingController` and the UI, binding the
/// ViewModel's `isBusy`/`payloads`/`activeTab`.
class GhSearchScreen extends StatefulWidget {
  @override
  _GhSearchScreenState createState() => _GhSearchScreenState();
}

class _GhSearchScreenState extends State<GhSearchScreen> {
  late final GhSearchViewModel _viewModel;

  TextEditingController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _viewModel = GhSearchViewModel(context.read<AuthModel>());
  }

  @override
  void dispose() {
    _controller!.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildInput() {
    final scheme = Theme.of(context).colorScheme;
    // M3 filled text field (app-wide InputDecorationTheme), with
    // search prefix icon and clear suffix button.
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.go,
      onSubmitted: (_) => _viewModel.search(_controller!.text),
      decoration: InputDecoration(
        hintText: 'Search',
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 8),
        prefixIcon: Icon(Octicons.search,
            size: 20, color: scheme.onSurfaceVariant),
        prefixIconConstraints: BoxConstraints(minWidth: 40),
        suffixIcon: IconButton(
          icon: Icon(Icons.clear, size: 18),
          onPressed: () {
            _controller!.clear();
            _viewModel.search('');
          },
        ),
      ),
    );
  }

  _onTabSwitch(int? index) {
    _viewModel.selectTab(index, _controller!.text);
  }

  static const tabs = ['Repositories', 'Users', 'Issues'];

  // static IconData _buildIconData(p) {
  //   if (p['isPrivate']) {
  //     return Octicons.lock;
  //   }
  //   if (p['isFork']) {
  //     return Octicons.repo_forked;
  //   }
  //   return Octicons.repo;
  // }

  Widget _buildItem(dynamic p) {
    switch (_viewModel.activeTab) {
      case 0:
        final r = p as GhRepoItem;
        final updatedAt = timeago.format(r.updatedAt!);
        return RepositoryItem.gh(
          owner: r.owner.login,
          avatarUrl: r.owner.avatarUrl,
          name: r.name,
          description: r.description,
          starCount: r.starCount,
          forkCount: r.forkCount,
          primaryLanguageName: r.languageName,
          primaryLanguageColor: r.languageColor,
          note: 'Updated $updatedAt',
          isPrivate: r.isPrivate,
          isFork: r.isFork,
        );
      case 1:
        final u = p as GhUserItem;
        return UserItem.github(
          login: u.login,
          name: u.name,
          avatarUrl: u.avatarUrl,
          bio: Text(u.bio ?? ''),
        );
      case 2:
      default:
        final i = p as GhIssueItem;
        return IssueItem(
          author: i.author?.login,
          avatarUrl: i.author?.avatarUrl,
          commentCount: i.comments,
          subtitle: '#' + i.number.toString(),
          title: i.title,
          updatedAt: i.updatedAt!,
          url: '/github' + Uri.parse(i.htmlUrl).path,
          isPr: i.isPullRequest,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final items = switch (_viewModel.activeTab) {
          0 => _viewModel.repos,
          1 => _viewModel.users,
          _ => _viewModel.issues,
        };

        final scaffold = CommonScaffold(
          title: _buildInput(),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: SegmentedButton<int>(
                      segments: tabs
                          .asMap()
                          .entries
                          .map((e) => ButtonSegment<int>(
                                value: e.key,
                                label: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8),
                                  child: Text(e.value),
                                ),
                              ))
                          .toList(),
                      selected: <int>{_viewModel.activeTab ?? 0},
                      showSelectedIcon: false,
                      onSelectionChanged: (selected) {
                        if (selected.isNotEmpty)
                          _onTabSwitch(selected.first);
                      },
                    ),
                  ),
                ),
                if (_viewModel.hasError)
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(_viewModel.errorMessage,
                        style: textTheme.bodyMedium
                            ?.copyWith(color: scheme.error)),
                  ),
                if (_viewModel.isBusy)
                  Loading()
                else
                  ...items.map(_buildItem).toList(),
              ],
            ),
          ),
          bottom: TabBar(
            onTap: _onTabSwitch,
            tabs: tabs.map((text) => Tab(text: text.toUpperCase())).toList(),
          ),
        );

        return DefaultTabController(
          length: tabs.length,
          child: scaffold,
        );
      },
    );
  }
}
