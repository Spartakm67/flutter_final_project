import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_final_project/services/liq_pay/liq_pay_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final WebViewController _controller;
  final liqPay = LiqPayService();

  @override
  void initState() {
    super.initState();

    final Map<String, dynamic> params = {
      "version": "3",
      "public_key": liqPay.publicKey,
      "action": "pay",
      "amount": "10",
      "currency": "UAH",
      "description": "Оплата замовлення",
      "order_id": "order_id_${DateTime.now().millisecondsSinceEpoch}",
      "sandbox": "1",
      "result_url": "https://yourdomain.com/payment-result",
    };

    final data = liqPay.getData(params);
    final signature = liqPay.getSignature(data);
    final html = liqPay.buildHtmlForm(data, signature);

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.contains("payment-result")) {
              // Після оплати
              Future.microtask(() {
                // Перевірка на наявність контексту в дереві
                if (mounted) {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Дякуємо!"),
                      content: const Text("Оплату успішно завершено."),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context); // Закриває AlertDialog
                            Navigator.pop(context); // Повертає до попереднього екрану
                          },
                          child: const Text("OK"),
                        ),
                      ],
                    ),
                  );
                }
              });

              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
        Uri.dataFromString(
          html,
          mimeType: 'text/html',
          encoding: Encoding.getByName('utf-8'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Оплата")),
      body: WebViewWidget(controller: _controller),
    );
  }
}
