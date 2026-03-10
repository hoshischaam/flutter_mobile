import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/midtrans_payment_model.dart';
import '../providers/saldo_provider.dart';

class MidtransPaymentPage extends StatefulWidget {
  const MidtransPaymentPage({super.key, required this.intent});

  final MidtransTopupIntent intent;

  @override
  State<MidtransPaymentPage> createState() => _MidtransPaymentPageState();
}

class _MidtransPaymentPageState extends State<MidtransPaymentPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _lastStatus;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (_) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Gagal memuat Midtrans (${error.errorCode}): ${error.description}',
                ),
              ),
            );
          },
          onNavigationRequest: (request) {
            _handlePotentialCallback(request.url);
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.intent.redirectUrl));
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _handlePotentialCallback(String url) async {
    if (!mounted) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final statusCode =
        uri.queryParameters['status_code'] ?? uri.queryParameters['statusCode'];
    final transactionStatus =
        uri.queryParameters['transaction_status'] ??
        uri.queryParameters['transactionStatus'];

    if (statusCode == null && transactionStatus == null) {
      return;
    }

    final saldoProvider = context.read<SaldoProvider>();

    try {
      final status = await saldoProvider.fetchPaymentStatus(
        widget.intent.orderId,
      );
      setState(() {
        _lastStatus = status.status;
      });

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Status pembayaran: ${status.status}')),
      );

      if (status.status == 'SETTLEMENT' ||
          status.status == 'SUCCESS' ||
          status.status == 'CAPTURE') {
        if (mounted) {
          navigator.pop(true);
        }
      }
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengecek status pembayaran: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(35, 196, 219, 1),
        title: const Text(
          'Pembayaran Midtrans',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () async {
            final navigator = Navigator.of(context);
            await _handlePotentialCallback(
              'https://callback.local?transaction_status=${_lastStatus ?? 'PENDING'}',
            );
            if (mounted) {
              navigator.pop(false);
            }
          },
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: Color.fromRGBO(35, 196, 219, 1),
              ),
            ),
        ],
      ),
    );
  }
}
