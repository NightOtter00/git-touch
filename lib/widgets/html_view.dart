import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:git_touch/utils/utils.dart';
import 'package:webview_flutter/webview_flutter.dart';

class HtmlView extends StatefulWidget {
  final String html;
  HtmlView(String text, {String? cssText, List<String> cssLinks = const []})
      : html = '<meta name="viewport" content="width=device-width">' +
            cssLinks
                .map((link) =>
                    '<link rel="stylesheet" href="$link" crossorigin="anonymous" />')
                .join('') +
            '<style>body{margin:12px}${cssText ?? ''}</style>' +
            text;

  @override
  _HtmlViewState createState() => _HtmlViewState();
}

class _HtmlViewState extends State<HtmlView> {
  late Timer timer;
  double? height;
  late final WebViewController controller;
  var loaded = false;

  updateHeight() async {
    final value = await controller
        .runJavaScriptReturningResult(
            "document.documentElement.scrollHeight;");
    // print(value);
    if (mounted) {
      setState(() {
        height = double.parse(value.toString());
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final uri = Uri.dataFromString(
      widget.html,
      mimeType: 'text/html',
      encoding: Encoding.getByName('utf-8'),
    );
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) async {
            timer.cancel();
            updateHeight();
          },
          onNavigationRequest: (request) async {
            if (loaded) {
              launchUrl(request.url); // TODO:
              return NavigationDecision.prevent;
            } else {
              loaded = true;
              return NavigationDecision.navigate;
            }
          },
        ),
      )
      ..loadRequest(uri);
    timer = Timer.periodic(Duration(milliseconds: 1000), (t) {
      updateHeight();
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height ??
          1, // must be integer(android). 0 would return the wrong height on page finished.
      child: WebViewWidget(controller: controller),
    );
  }
}
