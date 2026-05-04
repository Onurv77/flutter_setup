import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const WebViewPage(),
    );
  }
}

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),

          // İndirme linklerini yakala
          onNavigationRequest: (NavigationRequest request) async {
            final url = request.url;

            // İndirme uzantılarını kontrol et
            final downloadExtensions = [
              '.pdf', '.xlsx', '.xls', '.csv', '.docx', '.doc',
              '.zip', '.png', '.jpg', '.jpeg', '.mp4', '.mp3'
            ];

            final isDownload = downloadExtensions
                .any((ext) => url.toLowerCase().contains(ext));

            // blob: veya data: URL'leri de yakala
            final isBlobOrData =
                url.startsWith('blob:') || url.startsWith('data:');

            if (isDownload || isBlobOrData) {
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri,
                    mode: LaunchMode.externalApplication);
              }
              return NavigationDecision.prevent; // WebView'da açma
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
          Uri.parse("https://chatbotassistant-yu.streamlit.app/"));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chatbot App"),
        actions: [
          // Yenile butonu
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}