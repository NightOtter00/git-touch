
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/models/auth.dart';
import 'package:git_touch/models/code.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/scaffolds/single.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/widgets/action_button.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/viewmodels/settings_view_model.dart';
import 'package:git_touch/widgets/table_view.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:tuple/tuple.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SettingsViewModel(
      context.read<AuthModel>(),
      context.read<ThemeModel>(),
      context.read<CodeModel>(),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        // ThemeModel is still read here for the dialog helpers
        // (showActions/showConfirm need a context and stay in the View).
        final theme = Provider.of<ThemeModel>(context);
        return SingleScaffold(
      title: AppBarTitle('Settings'),
      body: Column(
        children: <Widget>[
          CommonStyle.verticalGap,
          TableView(
            hasIcon: false,
            headerText: 'system',
            items: [
              if (_viewModel.platform == PlatformType.github) ...[
                TableViewItem(
                  text: Text('GitHub status'),
                  url: 'https://www.githubstatus.com/',
                ),
                TableViewItem(
                  text: Text('Review Permissions'),
                  url:
                      'https://github.com/settings/connections/applications/$clientId',
                  rightWidget: Text(_viewModel.login ?? ''),
                ),
              ],
              if (_viewModel.platform == PlatformType.gitlab)
                TableViewItem(
                  text: Text('GitLab status'),
                  url: '${_viewModel.domain}/help',
                  rightWidget: FutureBuilder<String>(
                    future: _viewModel.gitlabVersionFuture,
                    builder: (context, snapshot) {
                      return Text(snapshot.data ?? '');
                    },
                  ),
                ),
              TableViewItem(
                text: Text('Switch accounts'),
                url: '/login',
                rightWidget: Text(_viewModel.login ?? ''),
              ),
              // Localization removed: no App Language row anymore.
            ],
          ),
          CommonStyle.verticalGap,
          TableView(headerText: 'theme', items: [
            TableViewItem(
              text: Text('Brightness'),
              rightWidget: Text(_viewModel.brightnessValue == AppBrightnessType.light
                  ? 'Light'
                  : _viewModel.brightnessValue == AppBrightnessType.dark
                      ? 'Dark'
                      : 'Follow system'),
              onTap: () {
                theme.showActions(context, [
                  for (var t in [
                    Tuple2('Follow System',
                        AppBrightnessType.followSystem),
                    Tuple2('Light',
                        AppBrightnessType.light),
                    Tuple2('Dark',
                        AppBrightnessType.dark),
                  ])
                    ActionItem(
                      text: t.item1,
                      onTap: (_) {
                        if (_viewModel.brightnessValue != t.item2)
                          _viewModel.setBrightness(t.item2);
                      },
                    )
                ]);
              },
            ),
            // Bugfix: the old "scaffold theme" row offered two picker
            // entries (material/Material) that both meant the same
            // value; with Cupertino removed there is only one theme,
            // so the row is gone entirely.
            TableViewItem(
              text: Text('Code Theme'),
              url: '/choose-code-theme',
              rightWidget: Text(
                  '${_viewModel.codeFontFamily}, ${_viewModel.codeFontSize}pt'),
            ),
            TableViewItem(
              text: Text('Markdown Render Engine'),
              rightWidget: Text(_viewModel.markdownValue == AppMarkdownType.flutter
                  ? 'Flutter'
                  : 'WebView'),
              onTap: () {
                theme.showActions(context, [
                  for (var t in [
                    Tuple2('Flutter',
                        AppMarkdownType.flutter),
                    Tuple2('WebView',
                        AppMarkdownType.webview),
                  ])
                    ActionItem(
                      text: t.item1,
                      onTap: (_) {
                        if (_viewModel.markdownValue != t.item2) {
                          _viewModel.setMarkdown(t.item2);
                        }
                      },
                    )
                ]);
              },
            ),
          ]),
          CommonStyle.verticalGap,
          TableView(headerText: 'feedback', items: [
            TableViewItem(
              text: Text('Submit an issue'),
              rightWidget: Text('git-touch/git-touch'),
              url: (_viewModel.platform == PlatformType.github
                      ? '/github'
                      : 'https://github.com') +
                  '/git-touch/git-touch/issues/new',
            ),
            TableViewItem(
              text: Text('Rate This App'),
              onTap: () {
                launchStoreReview(
                  androidAppId: 'io.github.pd4d10.gittouch',
                  iOSAppId: '1452042346',
                );
              },
            ),
            TableViewItem(
              text: Text('Email'),
              rightWidget: Text('pd4d10@gmail.com'),
              hideRightChevron: true,
              url: 'mailto:pd4d10@gmail.com',
            ),
          ]),
          CommonStyle.verticalGap,
          TableView(headerText: 'about', items: [
            TableViewItem(
                text: Text('Version'),
                rightWidget: FutureBuilder<String>(
                  future: _viewModel.appVersionFuture,
                  builder: (context, snapshot) {
                    return Text(snapshot.data ?? '');
                  },
                )),
            TableViewItem(
              text: Text('Source Code'),
              rightWidget: Text('git-touch/git-touch'),
              url: (_viewModel.platform == PlatformType.github
                      ? '/github'
                      : 'https://github.com') +
                  '/git-touch/git-touch',
            ),
          ])
        ],
        ),
      );
      },
    );
  }
}

/// About page (`/about`): app version and source code. Reachable
/// from the "Me" tab (Settings row below it); the same info also
/// lives in the "about" section at the bottom of Settings.
class AboutScreen extends StatefulWidget {
  @override
  _AboutScreenState createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<String> _versionFuture = () async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }();

  @override
  Widget build(BuildContext context) {
    return SingleScaffold(
      title: AppBarTitle('About'),
      body: Column(
        children: <Widget>[
          CommonStyle.verticalGap,
          TableView(headerText: 'about', items: [
            TableViewItem(
              text: Text('Version'),
              rightWidget: FutureBuilder<String>(
                future: _versionFuture,
                builder: (context, snapshot) {
                  return Text(snapshot.data ?? '');
                },
              ),
            ),
            TableViewItem(
              text: Text('Source Code'),
              rightWidget: Text('git-touch/git-touch'),
              url: 'https://github.com/git-touch/git-touch',
            ),
          ]),
        ],
      ),
    );
  }
}
