
import 'package:material_ui/material_ui.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/theme_map.dart';
import 'package:git_touch/models/code.dart';
import 'package:git_touch/models/theme.dart';
import 'package:git_touch/scaffolds/single.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:git_touch/widgets/app_bar_title.dart';
import 'package:git_touch/viewmodels/code_theme_view_model.dart';
import 'package:git_touch/widgets/table_view.dart';
import 'package:provider/provider.dart';

class CodeThemeScreen extends StatefulWidget {
  @override
  _CodeThemeScreenState createState() => _CodeThemeScreenState();
}

class _CodeThemeScreenState extends State<CodeThemeScreen> {
  late final CodeThemeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CodeThemeViewModel(
      context.read<CodeModel>(),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  // Sample-code string for the previews: pure View/UI content.
  String _getCode(bool isDark) => '''// ${isDark ? 'Dark' : 'Light'} Mode
import 'package:material_ui/material_ui.dart';

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Welcome to Flutter',
      home: Scaffold(
        appBar: AppBar(
          title: Text('Welcome to Flutter'),
        ),
        body: Center(
          child: Text('Hello World'),
        ),
      ),
    );
  }
}
''';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        // ThemeModel stays for showPicker (needs a context, View-side).
        final theme = Provider.of<ThemeModel>(context);
        return SingleScaffold(
      title: AppBarTitle('Code Theme'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CommonStyle.verticalGap,
          TableView(
            headerText: 'FONT STYLE',
            hasIcon: false,
            items: [
              TableViewItem(
                text: Text('Font Size'),
                rightWidget: Text(_viewModel.fontSize.toString()),
                onTap: () {
                  theme.showPicker(
                    context,
                    PickerGroupItem(
                      value: _viewModel.fontSize.toString(),
                      items: CodeModel.fontSizes
                          .map((v) =>
                              PickerItem(v.toString(), text: v.toString()))
                          .toList(),
                      onChange: (value) {
                        _viewModel.setFontSize(int.tryParse(value!) ?? 16);
                      },
                    ),
                  );
                },
              ),
              TableViewItem(
                text: Text('Font Family'),
                rightWidget: Text(_viewModel.fontFamily),
                onTap: () {
                  theme.showPicker(
                    context,
                    PickerGroupItem(
                      value: _viewModel.fontFamily,
                      items: CodeModel.fontFamilies
                          .map((v) => PickerItem(v, text: v))
                          .toList(),
                      onChange: (String? value) {
                        _viewModel.setFontFamily(value!);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
          CommonStyle.verticalGap,
          TableView(
            headerText: 'SYNTAX HIGHLIGHTING',
            items: [
              TableViewItem(
                text: Text('Light'),
                rightWidget: Text(_viewModel.theme),
                onTap: () {
                  theme.showPicker(
                    context,
                    PickerGroupItem(
                      value: _viewModel.theme,
                      items: CodeModel.themes
                          .map((v) => PickerItem(v, text: v))
                          .toList(),
                      onChange: (value) {
                        _viewModel.setTheme(value!);
                      },
                    ),
                  );
                },
              ),
              TableViewItem(
                text: Text('Dark'),
                rightWidget: Text(_viewModel.themeDark),
                onTap: () {
                  theme.showPicker(
                    context,
                    PickerGroupItem(
                      value: _viewModel.themeDark,
                      items: CodeModel.themes
                          .map((v) => PickerItem(v, text: v))
                          .toList(),
                      onChange: (value) {
                        _viewModel.setThemeDark(value!);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
          HighlightView(
            _getCode(false),
            language: 'dart',
            theme: themeMap[_viewModel.theme]!,
            textStyle: TextStyle(
              fontSize: _viewModel.fontSize.toDouble(),
              fontFamily: _viewModel.fontFamilyUsed,
            ),
            padding: CommonStyle.padding,
          ),
          HighlightView(
            _getCode(true),
            language: 'dart',
            theme: themeMap[_viewModel.themeDark]!,
            textStyle: TextStyle(
              fontSize: _viewModel.fontSize.toDouble(),
              fontFamily: _viewModel.fontFamilyUsed,
            ),
            padding: CommonStyle.padding,
          ),
        ],
        ),
      );
      },
    );
  }
}
