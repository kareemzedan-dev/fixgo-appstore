import 'dart:async';

import 'package:fixgo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebView extends StatefulWidget {
  const PaymentWebView({
    super.key,
    required this.url,
    required this.onPaymentSuccess,
  });

  final String url;
  final Future<bool> Function() onPaymentSuccess;

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController _controller;
  double _progress = 0;
  String? _loadError;
  String? _verificationError;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri?.host == 'thw.om' && uri?.path == '/success') {
              unawaited(_verifyPayment());
              return NavigationDecision.prevent;
            }
            if (uri?.host == 'thw.om' && uri?.path == '/cancel') {
              Navigator.of(context).pop(false);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onProgress: (progress) {
            if (mounted) {
              setState(() => _progress = progress / 100);
            }
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() => _loadError = error.description);
            }
          },
        ),
      );

    final uri = Uri.tryParse(widget.url);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      _loadError = 'The checkout URL is invalid.';
    } else {
      _controller.loadRequest(uri);
    }
  }

  Future<void> _verifyPayment() async {
    if (_isVerifying) return;
    setState(() {
      _isVerifying = true;
      _verificationError = null;
    });

    try {
      final isPaid = await widget.onPaymentSuccess();
      if (!mounted) return;
      if (isPaid) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _verificationError =
              'Payment is not confirmed yet. Please try checking again.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _verificationError = error.toString());
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).subscription),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_progress < 1 && _loadError == null)
            Align(
              alignment: Alignment.topCenter,
              child: LinearProgressIndicator(value: _progress),
            ),
          if (_loadError != null)
            ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 40),
                      const SizedBox(height: 12),
                      Text(_loadError!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _loadError = null;
                            _progress = 0;
                          });
                          _controller.reload();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (_isVerifying)
            ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Verifying payment...'),
                  ],
                ),
              ),
            ),
          if (_verificationError != null && !_isVerifying)
            ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.info_outline, size: 40),
                      const SizedBox(height: 12),
                      Text(_verificationError!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _verifyPayment,
                        child: const Text('Check again'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
