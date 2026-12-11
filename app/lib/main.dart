import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'services/local_server.dart';
import 'services/update_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF111318),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const ZhurnalApp());
}

class ZhurnalApp extends StatelessWidget {
  const ZhurnalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Журнал пропусков',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const WebAppShell(),
    );
  }
}

class WebAppShell extends StatefulWidget {
  const WebAppShell({super.key});

  @override
  State<WebAppShell> createState() => _WebAppShellState();
}

class _WebAppShellState extends State<WebAppShell> with WidgetsBindingObserver {
  final LocalWebServer _server = LocalWebServer();
  WebViewController? _controller;
  bool _ready = false;
  String? _bootError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initApp();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _controller != null) {
      _controller!.runJavaScript(
        'if(window._tgTick)window._tgTick();document.dispatchEvent(new Event("visibilitychange"));',
      );
    }
  }

  Future<void> _initApp() async {
    try {
      final pkg = await PackageInfo.fromPlatform();
      final startUrl = await _server.start('${pkg.version}_${pkg.buildNumber}');

      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF111318))
        ..setNavigationDelegate(
          NavigationDelegate(
            onNavigationRequest: (NavigationRequest request) {
              final uri = Uri.tryParse(request.url);
              if (uri != null &&
                  uri.host != '127.0.0.1' &&
                  uri.host != 'localhost' &&
                  uri.scheme != 'about' &&
                  uri.scheme != 'data' &&
                  uri.scheme != 'blob') {
                launchUrl(uri, mode: LaunchMode.externalApplication);
                return NavigationDecision.prevent;
              }
              return NavigationDecision.navigate;
            },
          ),
        );

      await controller.loadRequest(Uri.parse(startUrl));

      if (!mounted) return;
      setState(() {
        _controller = controller;
        _ready = true;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        UpdateService.showUpdateDialogIfAvailable(context);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _bootError = 'Ошибка запуска: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _server.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_controller != null && await _controller!.canGoBack()) {
          await _controller!.goBack();
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF111318),
        body: SafeArea(
          child: _bootError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _bootError!,
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : _ready && _controller != null
                  ? WebViewWidget(controller: _controller!)
                  : const Center(
                      child: CircularProgressIndicator(),
                    ),
        ),
      ),
    );
  }
}
