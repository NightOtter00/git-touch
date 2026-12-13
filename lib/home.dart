import 'package:material_ui/material_ui.dart';

import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/notification.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/screens/gl_search.dart';
import 'package:git_touch/screens/gl_explore.dart';
import 'package:git_touch/screens/gl_groups.dart';
import 'package:git_touch/screens/gl_user.dart';
import 'package:git_touch/screens/login.dart';
import 'package:git_touch/screens/gh_notification.dart';
import 'package:git_touch/screens/gh_user.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/viewmodels/home_view_model.dart';
import 'package:provider/provider.dart';
import 'package:git_touch/screens/gh_news.dart';
import 'package:git_touch/screens/gh_search.dart';
import 'package:git_touch/screens/gh_trending.dart';
import 'package:universal_io/io.dart';

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late final HomeViewModel _viewModel;

  // Bugfix: the five GlobalKey<NavigatorState> tab keys (and
  // getNavigatorKey below) were never used — the tabs are an
  // IndexedStack, not per-tab Navigators. Removed as dead code.

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel(
      context.read<AuthModel>(),
      context.read<NotificationModel>(),
    );
    final theme = context.read<ThemeModel>();
    Future.delayed(Duration(seconds: 5), () async {
      final info = await _viewModel.checkLatestRelease();
      if (!mounted || !info.hasUpdate) return;
      final res = await theme.showConfirm(context,
          Text('New version released. Would you like to download it?'));
      if (!mounted) return;
      if (res == true) {
        if (Platform.isIOS) {
          // go to app store
          launchStoreReview(iOSAppId: '1452042346');
        } else if (info.url != null) {
          theme.push(context, info.url!);
        }
      }
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildScreen(int index) {
    // print(Localizations.localeOf(context).toString());
    // return GlProjectScreen(32221);
    // return GhIssuesScreen('flutter', 'flutter', isPullRequest: true);
    // return GhIssueScreen('reactjs', 'rfcs', 29);
    // return GhIssueScreen('reactjs', 'rfcs', 68);
    // return Image.asset('images/spinner.webp', width: 32, height: 32);
    // return GhRepoScreen('shreyas1599', 'test');
    switch (_viewModel.platform) {
      case PlatformType.github:
        switch (index) {
          case 0:
            return GhNewsScreen();
          case 1:
            return GhNotificationScreen();
          case 2:
            return GhTrendingScreen();
          case 3:
            return GhSearchScreen();
          case 4:
            return GhViewer();
        }
        break;
      case PlatformType.gitlab:
        switch (index) {
          case 0:
            return GlExploreScreen();
          case 1:
            return GlGroupsScreenn();
          case 2:
            return GlSearchScreen();
          case 3:
            return GlUserScreen(null);
        }
        break;
    }
    return const SizedBox.shrink();
  }

  Widget _buildNotificationIcon(BuildContext context, IconData iconData) {
    int count = _viewModel.notificationCount;
    if (count == 0) {
      return Icon(iconData);
    }

    // String text = count > 99 ? '99+' : count.toString();
    return Stack(
      children: <Widget>[
        Icon(iconData),
        Positioned(
            right: -2,
            top: -2,
            child: Icon(Octicons.dot_fill,
                color: Theme.of(context).colorScheme.primary, size: 14))
      ],
    );
  }

  List<NavigationDestination> _buildDestinations(String platform) {
    final search = NavigationDestination(
      icon: Icon(Ionicons.search_outline),
      selectedIcon: Icon(Ionicons.search),
      label: 'Search',
    );
    final group = NavigationDestination(
      icon: Icon(Ionicons.people_outline),
      selectedIcon: Icon(Ionicons.people),
      label: 'Organizations',
    );
    final me = NavigationDestination(
      icon: Icon(Ionicons.person_outline),
      selectedIcon: Icon(Ionicons.person),
      label: 'Me',
    );
    final explore = NavigationDestination(
      icon: Icon(Ionicons.compass_outline),
      selectedIcon: Icon(Ionicons.compass),
      label: 'Explore',
    );

    switch (platform) {
      case PlatformType.github:
        return [
          NavigationDestination(
            icon: Icon(Ionicons.newspaper_outline),
            selectedIcon: Icon(Ionicons.newspaper),
            label: 'News',
          ),
          NavigationDestination(
            icon:
                _buildNotificationIcon(context, Ionicons.notifications_outline),
            selectedIcon:
                _buildNotificationIcon(context, Ionicons.notifications),
            label: 'Notification',
          ),
          NavigationDestination(
            icon: Icon(Ionicons.flame_outline),
            selectedIcon: Icon(Ionicons.flame),
            label: 'Trending',
          ),
          search,
          me,
        ];
      case PlatformType.gitlab:
        return [explore, group, search, me];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        if (_viewModel.platform == null) {
          return LoginScreen();
        }

        final destinations = _buildDestinations(_viewModel.platform!);

        return Scaffold(
          body: IndexedStack(
            index: _viewModel.activeTab,
            children: [
              for (var i = 0; i < destinations.length; i++) _buildScreen(i)
            ],
          ),
          // Material 3 navigation bar.
          bottomNavigationBar: NavigationBar(
            selectedIndex: _viewModel.activeTab,
            onDestinationSelected: (int index) {
              _viewModel.selectTab(index);
            },
            destinations: destinations,
          ),
        );
      },
    );
  }
}
