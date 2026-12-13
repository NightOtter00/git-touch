import 'package:material_ui/material_ui.dart';

import 'package:git_touch/scaffolds/common.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/gl_search_view_model.dart';
import 'package:git_touch/widgets/loading.dart';
import 'package:git_touch/widgets/user_item.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/widgets/repository_item.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:git_touch/models/gitlab.dart';

/// View for GitLab search. Query/results/tab state live in
/// [GlSearchViewModel]; this widget keeps only the
/// [TextEditingController] (a pure UI concern), creates the
/// ViewModel once in `initState` and binds the payload with an
/// [AnimatedBuilder].
class GlSearchScreen extends StatefulWidget {
  @override
  _GlSearchScreenState createState() => _GlSearchScreenState();
}

class _GlSearchScreenState extends State<GlSearchScreen> {
  late final GlSearchViewModel _viewModel;

  TextEditingController? _controller;

  @override
  void initState() {
    super.initState();
    _viewModel = GlSearchViewModel(context.read<AuthModel>());
    _controller = TextEditingController();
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

  void _onTabSwitch(int? index) {
    _viewModel.selectTab(index, _controller!.text);
  }

  static const tabs = ['Projects', 'Users'];

  Widget _buildItem(_p) {
    if (_viewModel.activeTab == 0) {
      final p = _p as GitlabProject;
      final updatedAt = timeago.format(p.lastActivityAt!);
      return RepositoryItem.gl(
        payload: p,
        note: 'Updated $updatedAt',
      );
    } else {
      final p = _p as GitlabUser;
      return UserItem.gitlab(
        login: p.username,
        name: p.name,
        id: p.id,
        avatarUrl: p.avatarUrl,
        bio: Text(p.bio ?? ''),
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
                else if (_viewModel.activeTab == 0)
                  ..._viewModel.projects.map(_buildItem).toList()
                else
                  ..._viewModel.users.map(_buildItem).toList(),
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
