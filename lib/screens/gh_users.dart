import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/scaffolds/list_stateful.dart';
import 'package:git_touch/viewmodels/gh_users_view_model.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/widgets/user_item.dart';
import 'package:provider/provider.dart';

/// View for the followers list. Fetching lives in
/// [GhFollowersViewModel]; this widget only creates it (once,
/// in `initState`) and binds the item template.
class GhFollowers extends StatefulWidget {
  final String login;
  GhFollowers(this.login);

  @override
  _GhFollowersState createState() => _GhFollowersState();
}

class _GhFollowersState extends State<GhFollowers> {
  late final GhFollowersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhFollowersViewModel(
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
    return ListScaffold(
      title: AppBarTitle('Followers'),
      viewModel: _viewModel,
      itemBuilder: (p) {
        return UserItem.rest(p);
      },
    );
  }
}

/// View for the following list. Fetching lives in
/// [GhFollowingViewModel]; this widget only creates it (once,
/// in `initState`) and binds the item template.
class GhFollowing extends StatefulWidget {
  final String login;
  GhFollowing(this.login);

  @override
  _GhFollowingState createState() => _GhFollowingState();
}

class _GhFollowingState extends State<GhFollowing> {
  late final GhFollowingViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhFollowingViewModel(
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
    return ListScaffold(
      title: AppBarTitle('Following'),
      viewModel: _viewModel,
      itemBuilder: (p) {
        return UserItem.rest(p);
      },
    );
  }
}

/// View for the members list. Fetching lives in
/// [GhMembersViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhMembers extends StatefulWidget {
  final String login;
  GhMembers(this.login);

  @override
  _GhMembersState createState() => _GhMembersState();
}

class _GhMembersState extends State<GhMembers> {
  late final GhMembersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhMembersViewModel(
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
    return ListScaffold(
      title: AppBarTitle('Members'),
      viewModel: _viewModel,
      itemBuilder: (p) {
        return UserItem.rest(p);
      },
    );
  }
}

/// View for the watchers list. Fetching lives in
/// [GhWachersViewModel]; this widget only creates it (once, in
/// `initState`) and binds the item template.
class GhWachers extends StatefulWidget {
  final String owner;
  final String name;
  GhWachers(this.owner, this.name);

  @override
  _GhWachersState createState() => _GhWachersState();
}

class _GhWachersState extends State<GhWachers> {
  late final GhWachersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhWachersViewModel(
      context.read<AuthModel>(),
      widget.owner,
      widget.name,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListScaffold(
      title: AppBarTitle('Wachers'),
      viewModel: _viewModel,
      itemBuilder: (p) {
        return UserItem.rest(p);
      },
    );
  }
}

/// View for the stargazers list. Fetching lives in
/// [GhStargazersViewModel]; this widget only creates it (once,
/// in `initState`) and binds the item template.
class GhStargazers extends StatefulWidget {
  final String owner;
  final String name;
  GhStargazers(this.owner, this.name);

  @override
  _GhStargazersState createState() => _GhStargazersState();
}

class _GhStargazersState extends State<GhStargazers> {
  late final GhStargazersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GhStargazersViewModel(
      context.read<AuthModel>(),
      widget.owner,
      widget.name,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListScaffold(
      title: AppBarTitle('Stargazers'),
      viewModel: _viewModel,
      itemBuilder: (p) {
        return UserItem.rest(p);
      },
    );
  }
}
