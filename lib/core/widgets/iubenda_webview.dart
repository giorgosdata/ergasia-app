import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// In-app WebView for Iubenda hosted documents (Privacy Policy / Terms).
///
/// If [configured] is false (placeholder IDs still in IubendaConfig) we show
/// a friendly placeholder instead of trying to load a broken URL — keeps
/// dev builds usable until the real Iubenda IDs are wired in.
class IubendaWebView extends StatefulWidget {
  const IubendaWebView({
    super.key,
    required this.url,
    required this.configured,
  });

  final String url;
  final bool configured;

  @override
  State<IubendaWebView> createState() => _IubendaWebViewState();
}

class _IubendaWebViewState extends State<IubendaWebView> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (!widget.configured) return;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          if (mounted) setState(() => _loading = false);
        },
        onWebResourceError: (err) {
          // Subresource errors fire constantly on Iubenda pages (fonts, ads
          // blocked by App Check, etc). Only treat the main frame failing
          // as a real error so we don't show the fallback every time.
          if (err.isForMainFrame ?? false) {
            if (mounted) {
              setState(() {
                _loading = false;
                _failed = true;
              });
            }
          }
        },
      ))
      ..loadRequest(Uri.parse(widget.url));
  }

  Future<void> _openExternally() async {
    final uri = Uri.parse(widget.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.configured) {
      return const _PlaceholderNotice();
    }

    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.black45),
              const SizedBox(height: 12),
              const Text(
                'Could not load. Open in browser?',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _openExternally,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open'),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_loading)
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

class _PlaceholderNotice extends StatelessWidget {
  const _PlaceholderNotice();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Iubenda IDs not configured yet.\n\n'
          'Set privacyPolicyId / termsId in '
          'lib/services/iubenda/iubenda_config.dart',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54),
        ),
      ),
    );
  }
}
